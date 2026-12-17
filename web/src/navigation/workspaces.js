export const WORKSPACES = {
  admin: {
    label: 'Admin',
    hostLabel: 'admin.<domain>',
    roles: ['Coordinator', 'Administrator'],
    signIn: '/login',
  },
  charity: {
    label: 'Charity',
    hostLabel: 'charity.<domain>',
    roles: ['RecipientRepresentative'],
    signIn: '/login',
    signUp: '/register/charity',
  },
  requester: {
    label: 'Requester',
    hostLabel: 'requester.<domain>',
    roles: ['Beneficiary', 'ThirdPartyRequester'],
    signIn: '/login',
    signUp: '/register',
  },
};

const ROUTE_WORKSPACES = [
  [/^\/coordinator(?:\/|$)/, 'admin'],
  [/^\/charity(?:\/|$)/, 'charity'],
  [/^\/requests(?:\/|$)/, 'requester'],
  [/^\/register\/beneficiary(?:\/|$)/, 'requester'],
  [/^\/register\/requester(?:\/|$)/, 'requester'],
  [/^\/requester(?:\/|$)/, 'requester'],
  [/^\/register\/charity(?:\/|$)/, 'charity'],
  [/^\/demo(?:\/|$)/, 'requester'],
];

export function workspaceFromHostname(hostname = '') {
  const firstLabel = hostname.toLowerCase().split('.')[0];
  return WORKSPACES[firstLabel] ? firstLabel : null;
}

export function workspaceForPath(path) {
  return ROUTE_WORKSPACES.find(([pattern]) => pattern.test(path))?.[1] ?? null;
}

export function hasWorkspaceRole(workspace, roles = []) {
  return Boolean(workspace && WORKSPACES[workspace].roles.some(role => roles.includes(role)));
}

export function workspaceForRoles(roles = [], preferredWorkspace = null) {
  if (hasWorkspaceRole(preferredWorkspace, roles)) return preferredWorkspace;
  return Object.keys(WORKSPACES).find(workspace => hasWorkspaceRole(workspace, roles)) ?? null;
}

export function workspaceHostUrl(workspace, location = window.location) {
  const labels = location.hostname.split('.');
  const domain = labels.length > 1 ? labels.slice(1).join('.') : location.hostname;
  const port = location.port ? `:${location.port}` : '';
  return `${location.protocol}//${workspace}.${domain}${port}`;
}
