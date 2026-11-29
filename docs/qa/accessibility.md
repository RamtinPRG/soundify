# Accessibility and RTL checks (pending device validation)

- Use TalkBack: check focus order, names of icon-only controls, selected navigation
  and queue state, distinct row and contextual actions, loading/error announcements.
- At 100%, 150% and 200% font size, verify no clipped text, and all actions reachable.
- Verify Persian layout mirrors forward chevrons but not playback transport,
  elapsed time or one-time codes. Test Persian, Latin, mixed and blank metadata.
- Verify meaningful status text alongside color (errors, verification, security).
- Check 48 logical pixel touch targets, contrast, keyboard navigation and focus.
- Test OS reduced motion on/off and app preference on/off. The OS request wins.

Automated token contrast is only a baseline, not a certification of all rendered
contrast or screen-reader behavior. Record device, screen, setting and result.
