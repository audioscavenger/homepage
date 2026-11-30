import {
  WiCloudy,
  WiDayCloudy,
  WiDayFog,
  WiDayHaze,
  WiDayRain,
  WiDayRainMix,
  WiDayShowers,
  WiDaySleet,
  WiDaySnow,
  WiDaySprinkle,
  WiDayStormShowers,
  WiDaySunny,
  WiDayThunderstorm,
  WiDust,
  WiNightAltCloudy,
  WiNightAltRain,
  WiNightAltRainMix,
  WiNightAltShowers,
  WiNightAltSleet,
  WiNightAltSnow,
  WiNightAltSprinkle,
  WiNightAltStormShowers,
  WiNightAltThunderstorm,
  WiNightClear,
  WiNightFog,
  WiSandstorm,
  WiSmoke,
  WiStrongWind,
  WiTornado,
  WiWindy,
} from "react-icons/wi";

const conditions = [
  {
    code: 200,
    icon: {
      day: WiDayStormShowers,
      night: WiNightAltStormShowers,
    },
  },
  {
    code: 201,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 202,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 210,
    icon: {
      day: WiDayStormShowers,
      night: WiNightAltStormShowers,
    },
  },
  {
    code: 211,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 212,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 221,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 230,
    icon: {
      day: WiDayStormShowers,
      night: WiNightAltStormShowers,
    },
  },
  {
    code: 231,
    icon: {
      day: WiDayStormShowers,
      night: WiNightAltStormShowers,
    },
  },
  {
    code: 232,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },

  {
    code: 300,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 301,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 302,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 310,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 311,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 312,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 313,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 314,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 321,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },

  {
    code: 500,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 501,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 502,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 503,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 504,
    icon: {
      day: WiDayRain,
      night: WiNightAltRain,
    },
  },
  {
    code: 511,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 520,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 521,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 522,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 531,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },

  {
    code: 600,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 601,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 602,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 611,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 612,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 613,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 615,
    icon: {
      day: WiDayRainMix,
      night: WiNightAltRainMix,
    },
  },
  {
    code: 616,
    icon: {
      day: WiDayRainMix,
      night: WiNightAltRainMix,
    },
  },
  {
    code: 620,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 621,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 622,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },

  {
    code: 701,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 711,
    icon: {
      day: WiSmoke,
      night: WiSmoke,
    },
  },
  {
    code: 721,
    icon: {
      day: WiDayHaze,
      night: WiWindy,
    },
  },
  {
    code: 731,
    icon: {
      day: WiDust,
      night: WiDust,
    },
  },
  {
    code: 741,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 751,
    icon: {
      day: WiDust,
      night: WiDust,
    },
  },
  {
    code: 761,
    icon: {
      day: WiSandstorm,
      night: WiSandstorm,
    },
  },
  {
    code: 762,
    icon: {
      day: WiDust,
      night: WiDust,
    },
  },
  {
    code: 771,
    icon: {
      day: WiStrongWind,
      night: WiStrongWind,
    },
  },

  {
    code: 781,
    icon: {
      day: WiTornado,
      night: WiTornado,
    },
  },

  {
    code: 800,
    icon: {
      day: WiDaySunny,
      night: WiNightClear,
    },
  },

  {
    code: 801,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 802,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 803,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 804,
    icon: {
      day: WiCloudy,
      night: WiCloudy,
    },
  },
];

export default function mapIcon(weatherStatusCode, timeOfDay) {
  const mapping = conditions.find((condition) => condition.code === weatherStatusCode);

  if (mapping) {
    if (timeOfDay === "day") {
      return mapping.icon.day;
    }

    if (timeOfDay === "night") {
      return mapping.icon.night;
    }
  }

  return WiDaySunny;
}
