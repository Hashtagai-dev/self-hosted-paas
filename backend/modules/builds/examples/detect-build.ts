// Reference: "push code, it builds" without a Dockerfile. Look at the repository's files to choose how to
// build and run it (the idea behind Nixpacks / Railpack / Heroku buildpacks). A Dockerfile always wins.
export interface RepoSnapshot {
  files: Set<string>;                               // paths at the repo root (and a few known subpaths)
  packageJson?: { scripts?: Record<string, string>; dependencies?: Record<string, string>; devDependencies?: Record<string, string>; engines?: { node?: string } };
}

export interface BuildPlan {
  kind: 'dockerfile' | 'node' | 'static' | 'python' | 'go' | 'unknown';
  framework?: string;
  install?: string;
  build?: string;
  start?: string;
  port: number;
  outputDir?: string;                               // for static sites, served by a tiny web server
  reasons: string[];                                // shown in the UI: "Found next in dependencies"
}

function packageManager(files: Set<string>): 'pnpm' | 'yarn' | 'bun' | 'npm' {
  if (files.has('pnpm-lock.yaml')) return 'pnpm';
  if (files.has('yarn.lock')) return 'yarn';
  if (files.has('bun.lockb') || files.has('bun.lock')) return 'bun';
  return 'npm';
}

const installCommand = { pnpm: 'pnpm install --frozen-lockfile', yarn: 'yarn install --frozen-lockfile', bun: 'bun install --frozen-lockfile', npm: 'npm ci' };

export function detectBuild(repo: RepoSnapshot): BuildPlan {
  const { files } = repo;
  if (files.has('Dockerfile')) return { kind: 'dockerfile', port: 3000, reasons: ['Found a Dockerfile; using it as-is (set the port in the app settings)'] };

  if (files.has('package.json')) {
    const pkg = repo.packageJson ?? {};
    const deps = { ...pkg.dependencies, ...pkg.devDependencies };
    const pm = packageManager(files);
    const run = (script: string) => (pm === 'npm' ? `npm run ${script}` : `${pm} run ${script}`);
    const base = { kind: 'node' as const, install: installCommand[pm], reasons: [`Found package.json (${pm})`] };

    if (deps.next) return { ...base, framework: 'Next.js', build: run('build'), start: run('start'), port: 3000, reasons: [...base.reasons, 'Found next in dependencies'] };
    if (deps['@angular/core']) {
      const ssr = Boolean(deps['@angular/ssr']);
      return ssr
        ? { ...base, framework: 'Angular (SSR)', build: run('build'), start: 'node dist/*/server/server.mjs', port: 4000, reasons: [...base.reasons, 'Found @angular/ssr'] }
        : { ...base, kind: 'static', framework: 'Angular', build: run('build'), outputDir: 'dist/*/browser', port: 80, reasons: [...base.reasons, 'Found @angular/core without SSR: static site'] };
    }
    if (deps.vite && !pkg.scripts?.start) return { ...base, kind: 'static', framework: 'Vite', build: run('build'), outputDir: 'dist', port: 80, reasons: [...base.reasons, 'Found vite and no start script: static site'] };
    if (deps['@nestjs/core']) return { ...base, framework: 'NestJS', build: run('build'), start: 'node dist/main.js', port: 3000, reasons: [...base.reasons, 'Found @nestjs/core'] };
    if (pkg.scripts?.start) return { ...base, build: pkg.scripts.build ? run('build') : undefined, start: run('start'), port: 3000, reasons: [...base.reasons, 'Using the start script'] };
    return { kind: 'unknown', port: 3000, reasons: [...base.reasons, 'No start script and no known framework: add a start script or a Dockerfile'] };
  }

  if (files.has('requirements.txt') || files.has('pyproject.toml')) {
    const django = files.has('manage.py');
    return {
      kind: 'python', framework: django ? 'Django' : undefined,
      install: files.has('pyproject.toml') && files.has('uv.lock') ? 'uv sync --frozen' : 'pip install -r requirements.txt',
      start: django ? 'gunicorn config.wsgi --bind 0.0.0.0:8000' : 'uvicorn main:app --host 0.0.0.0 --port 8000',
      port: 8000, reasons: [django ? 'Found manage.py: Django' : 'Found Python dependencies: assuming an ASGI app in main.py (change the start command if not)'],
    };
  }
  if (files.has('go.mod')) return { kind: 'go', build: 'go build -o /app/server .', start: '/app/server', port: 8080, reasons: ['Found go.mod'] };
  if (files.has('index.html')) return { kind: 'static', outputDir: '.', port: 80, reasons: ['Found index.html: static site'] };
  return { kind: 'unknown', port: 3000, reasons: ['Could not detect the language: add a Dockerfile'] };
}
