// Sentinel returned by route-group handlers when no route in the group matched.
// Lets the entry dispatcher keep the original first-match-wins if-chain order:
// any value a handler returns (even undefined) is passed through unchanged.
export const NO_MATCH = Symbol('no-match');
