import WebSocket from "ws";

import getServiceWidget from "utils/config/service-helpers";
import createLogger from "utils/logger";
import { formatApiCall, sanitizeErrorURL } from "utils/proxy/api-helpers";
import credentialedProxyHandler from "utils/proxy/handlers/credentialed";
import validateWidgetData from "utils/proxy/validate-widget-data";
import widgets from "widgets/widgets";

const logger = createLogger("truenasProxyHandler");

function waitForEvent(ws, handler, { event = "message", parseJson = true } = {}) {
  return new Promise((resolve, reject) => {
    const timeout = setTimeout(() => {
      cleanup();
      reject(new Error("TrueNAS websocket wait timed out"));
    }, 10_000);

    const handleEvent = (payload) => {
      try {
        let parsed = payload;
        if (parseJson) {
          if (Buffer.isBuffer(payload)) {
            parsed = JSON.parse(payload.toString());
          } else if (typeof payload === "string") {
            parsed = JSON.parse(payload);
          }
        }
        const handlerResult = handler(parsed);
        if (handlerResult !== undefined) {
          cleanup();
          if (handlerResult instanceof Error) {
            reject(handlerResult);
          } else {
            resolve(handlerResult);
          }
        }
      } catch (error) {
        cleanup();
        reject(error);
      }
    };

    const handleError = (err) => {
      cleanup();
      logger.error("TrueNAS websocket error: %s", err?.message ?? err);
      reject(err);
    };

    const handleClose = () => {
      cleanup();
      logger.debug("TrueNAS websocket connection closed unexpectedly");
      reject(new Error("TrueNAS websocket closed the connection"));
    };

    function cleanup() {
      clearTimeout(timeout);
      ws.off(event, handleEvent);
      ws.off("error", handleError);
      ws.off("close", handleClose);
    }

    ws.on(event, handleEvent);
    ws.on("error", handleError);
    ws.on("close", handleClose);
  });
}

let nextId = 1;
async function sendMethod(ws, method, params = []) {
  const id = nextId++;
  const payload = { jsonrpc: "2.0", id, method, params };
  ws.send(JSON.stringify(payload));

  return waitForEvent(ws, (message) => {
    if (message?.id !== id) {
      return undefined;
    }
    if (message?.error) {
      return new Error(message.error?.message || JSON.stringify(message.error));
    }
    return message?.result ?? message;
  });
}

async function authenticate(ws, widget) {
  if (widget?.key) {
    try {
      const apiKeyResult = await sendMethod(ws, "auth.login_with_api_key", [widget.key]);
      if (apiKeyResult === true) {
        return;
      }
      logger.warn("TrueNAS API key authentication failed, falling back to username/password when available.");
    } catch (error) {
      logger.error("TrueNAS API key authentication failed: %s", error?.message ?? error);
    }
  }

  if (widget?.username && widget?.password) {
    const loginResult = await sendMethod(ws, "auth.login", [widget.username, widget.password]);
    if (loginResult === true) {
      return;
    }
    logger.warn("TrueNAS username/password authentication failed.");
  }

  throw new Error("TrueNAS authentication failed");
}

export default async function truenasProxyHandler(req, res, map) {
  const { group, service, endpoint, index } = req.query;
  if (!group || !service) {
    logger.debug("Invalid or missing service '%s' or group '%s'", service, group);
    return res.status(400).json({ error: "Invalid proxy service type" });
  }

  const widget = await getServiceWidget(group, service, index);

  if (!widget) {
    logger.debug("Invalid or missing widget for service '%s' in group '%s'", service, group);
    return res.status(400).json({ error: "Invalid proxy service type" });
  }

  if (!endpoint) {
    return res.status(204).end();
  }

  const version = Number(widget.version ?? 1);
  if (Number.isNaN(version) || version < 2) {
    // Use legacy REST proxy for version 1
    return credentialedProxyHandler(req, res, map);
  }

  const mappingEntry = Object.values(widgets[widget.type].mappings).find((mapping) => mapping.endpoint === endpoint);
  const wsMethod = mappingEntry.wsMethod;

  if (!wsMethod) {
    logger.debug("Missing wsMethod mapping for TrueNAS endpoint %s", endpoint);
    return res.status(500).json({ error: "Missing wsMethod mapping." });
  }

  try {
    let data;
    const wsUrl = new URL(formatApiCall(widgets[widget.type].wsAPI, { ...widget }));
    const useSecure = wsUrl.protocol === "https:" || Boolean(widget.key); // API key requires secure connection
    wsUrl.protocol = useSecure ? "wss:" : "ws:";
    const ws = new WebSocket(wsUrl, { rejectUnauthorized: false });
    await waitForEvent(ws, () => true, { event: "open", parseJson: false }); // wait for open
    try {
      await authenticate(ws, widget);
      data = await sendMethod(ws, wsMethod);
    } finally {
      ws.close();
    }

    if (!validateWidgetData(widget, endpoint, data)) {
      return res.status(500).json({ error: { message: "Invalid data", url: sanitizeErrorURL(widget.url), data } });
    }

    if (map) {
      data = map(data);
    }

    return res.status(200).json(data);
  } catch (error) {
    if (error?.status) {
      return res.status(error.status).json({ error: error.message });
    }
    logger.error("Websocket call for TrueNAS failed: %s", error?.message ?? error);
    return res.status(500).json({ error: error?.message ?? "TrueNAS websocket call failed" });
  }
}
