import {
  WiDayShowers,
  WiDaySnow,
  WiDaySprinkle,
  WiDayStormShowers,
  WiDaySunny,
  WiDayThunderstorm,
  WiNightAltShowers,
  WiNightAltSnow,
  WiNightAltSprinkle,
  WiNightAltStormShowers,
  WiNightAltThunderstorm,
} from "react-icons/wi";
import { describe, expect, it } from "vitest";

import mapIcon from "./openmeteo-condition-map";

describe("utils/weather/openmeteo-condition-map", () => {
  it("maps known condition codes to day/night icons", () => {
    expect(mapIcon(95, "day")).toBe(WiDayThunderstorm);
    expect(mapIcon(95, "night")).toBe(WiNightAltThunderstorm);
  });

  it("maps rain shower and snow codes correctly", () => {
    [80].forEach((code) => {
      expect(mapIcon(code, "day")).toBe(WiDaySprinkle);
      expect(mapIcon(code, "night")).toBe(WiNightAltSprinkle);
    });
    [81].forEach((code) => {
      expect(mapIcon(code, "day")).toBe(WiDayShowers);
      expect(mapIcon(code, "night")).toBe(WiNightAltShowers);
    });
    [82].forEach((code) => {
      expect(mapIcon(code, "day")).toBe(WiDayStormShowers);
      expect(mapIcon(code, "night")).toBe(WiNightAltStormShowers);
    });
    [85, 86].forEach((code) => {
      expect(mapIcon(code, "day")).toBe(WiDaySnow);
      expect(mapIcon(code, "night")).toBe(WiNightAltSnow);
    });
  });

  it("falls back to a default icon for unknown codes", () => {
    expect(mapIcon(999_999, "day")).toBe(WiDaySunny);
  });
});
