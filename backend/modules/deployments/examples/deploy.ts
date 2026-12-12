// Reference: a zero-downtime deployment as explicit steps. The new container starts next to the old one;
// traffic moves only after it is healthy; the old one stops after a grace period. Any failure before the
// switch leaves the old version serving, so a bad deploy never takes the site down.
export type DeployStep = 'queued' | 'cloning' | 'building' | 'starting' | 'health_checking' | 'switching' | 'draining' | 'done' | 'failed' | 'cancelled';

export interface DeployState { step: DeployStep; healthAttempts: number; error?: string; servingDeploymentId: string | null }

export type DeployEvent =
  | { type: 'next' }                                       // the current step finished successfully
  | { type: 'health'; ok: boolean }
  | { type: 'error'; message: string }
  | { type: 'cancel' };

export const MAX_HEALTH_ATTEMPTS = 30;                     // e.g. every 2 s = one minute to become healthy

const FORWARD: Partial<Record<DeployStep, DeployStep>> = {
  queued: 'cloning', cloning: 'building', building: 'starting', starting: 'health_checking', switching: 'draining', draining: 'done',
};

/** Steps after which the new version is (or will be) serving: cancelling then is no longer possible. */
const PAST_SWITCH = new Set<DeployStep>(['switching', 'draining', 'done']);

export function advance(state: DeployState, event: DeployEvent, newDeploymentId: string): DeployState {
  if (state.step === 'done' || state.step === 'failed' || state.step === 'cancelled') return state;

  if (event.type === 'cancel') {
    return PAST_SWITCH.has(state.step) ? state : { ...state, step: 'cancelled' };
  }
  if (event.type === 'error') {
    // Before the switch: the old version keeps serving. After: the traffic is already on the new version.
    return { ...state, step: 'failed', error: event.message };
  }
  if (state.step === 'health_checking') {
    if (event.type !== 'health') return state;
    if (event.ok) return { ...state, step: 'switching' };
    const healthAttempts = state.healthAttempts + 1;
    return healthAttempts >= MAX_HEALTH_ATTEMPTS
      ? { ...state, healthAttempts, step: 'failed', error: `Not healthy after ${healthAttempts} checks; the previous version is still serving` }
      : { ...state, healthAttempts };
  }
  if (event.type !== 'next') return state;
  const nextStep = FORWARD[state.step];
  if (!nextStep) return state;
  return { ...state, step: nextStep, servingDeploymentId: nextStep === 'draining' ? newDeploymentId : state.servingDeploymentId };
}

/** Routing labels for the reverse proxy (Traefik) of one app: HTTPS with Let's Encrypt, HTTP → HTTPS. */
export function traefikLabels(appSlug: string, domains: string[], port: number): Record<string, string> {
  const hostRule = domains.map((domain) => `Host(\`${domain}\`)`).join(' || ');
  const router = `app-${appSlug}`;
  return {
    'traefik.enable': 'true',
    [`traefik.http.routers.${router}.rule`]: hostRule,
    [`traefik.http.routers.${router}.entrypoints`]: 'websecure',
    [`traefik.http.routers.${router}.tls.certresolver`]: 'letsencrypt',
    [`traefik.http.routers.${router}-http.rule`]: hostRule,
    [`traefik.http.routers.${router}-http.entrypoints`]: 'web',
    [`traefik.http.routers.${router}-http.middlewares`]: 'redirect-to-https',
    [`traefik.http.services.${router}.loadbalancer.server.port`]: String(port),
    [`traefik.http.services.${router}.loadbalancer.healthcheck.path`]: '/health',
  };
}
