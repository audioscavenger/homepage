---
title: 9Router
description: 9Router Widget Configuration
---

Learn more about [9Router](https://github.com/decolua/9router).

The password is the one used to log in to the 9Router dashboard. The widget logs in with it and reuses the session while it stays valid, so a dashboard password is all it needs.

Allowed fields: `["providers", "models", "combos", "activeRequests"]`.

```yaml
widget:
  type: 9router
  url: http://9router.host.or.ip:20128
  password: your9routerpassword
```
