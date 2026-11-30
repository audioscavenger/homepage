import fs from "node:fs";
import path from "node:path";

import { withAuth } from "utils/auth";

async function handler(req, res) {
  const file = process.env.UPDATE_STATUS_FILE || path.join(process.cwd(), ".update-failure.json");

  try {
    if (!fs.existsSync(file)) {
      return res.status(200).json({ failed: false });
    }
    const data = JSON.parse(fs.readFileSync(file, "utf8"));
    return res.status(200).json({ failed: true, ...data });
  } catch {
    // File unreadable or invalid JSON: treat as no failure.
    return res.status(200).json({ failed: false });
  }
}

export default withAuth(handler);
