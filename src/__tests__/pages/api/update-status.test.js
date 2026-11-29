import fs from "fs";
import os from "os";
import path from "path";
import { afterEach, beforeEach, describe, expect, it } from "vitest";

import createMockRes from "test-utils/create-mock-res";

import handler from "pages/api/update-status";

describe("pages/api/update-status", () => {
  let dir;
  const original = process.env.UPDATE_STATUS_FILE;

  beforeEach(() => {
    dir = fs.mkdtempSync(path.join(os.tmpdir(), "homepage-status-"));
    process.env.UPDATE_STATUS_FILE = path.join(dir, ".update-failure.json");
  });

  afterEach(() => {
    fs.rmSync(dir, { recursive: true, force: true });
    if (original === undefined) delete process.env.UPDATE_STATUS_FILE;
    else process.env.UPDATE_STATUS_FILE = original;
  });

  it("reports no failure when status file absent", () => {
    const res = createMockRes();
    handler({}, res);
    expect(res.body).toEqual({ failed: false });
  });

  it("reports failure with status-file contents when present", () => {
    fs.writeFileSync(
      process.env.UPDATE_STATUS_FILE,
      JSON.stringify({ tag: "v2.8.0", timestamp: "2026-11-29T00:00:00Z", error: "build failed" }),
    );
    const res = createMockRes();
    handler({}, res);
    expect(res.body.failed).toBe(true);
    expect(res.body.tag).toBe("v2.8.0");
    expect(res.body.error).toBe("build failed");
  });
});
