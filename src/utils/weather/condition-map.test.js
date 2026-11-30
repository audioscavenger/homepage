import { WiDaySunny, WiNightClear } from "react-icons/wi";
import { describe, expect, it } from "vitest";

import mapIcon from "./condition-map";

describe("utils/weather/condition-map", () => {
  it("maps known condition codes to day/night icons", () => {
    expect(mapIcon(1000, "day")).toBe(WiDaySunny);
    expect(mapIcon(1000, "night")).toBe(WiNightClear);
  });

  it("falls back to a default icon for unknown codes", () => {
    expect(mapIcon(999_999, "day")).toBe(WiDaySunny);
  });
});
