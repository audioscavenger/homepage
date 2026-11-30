import {
  WiDayCloudy,
  WiDayFog,
  WiDayShowers,
  WiDaySleet,
  WiDaySnow,
  WiDaySprinkle,
  WiDayStormShowers,
  WiDaySunny,
  WiDayThunderstorm,
  WiNightAltCloudy,
  WiNightAltShowers,
  WiNightAltSleet,
  WiNightAltSnow,
  WiNightAltSprinkle,
  WiNightAltStormShowers,
  WiNightAltThunderstorm,
  WiNightFog,
} from "react-icons/wi";

// see https://open-meteo.com/en/docs

const conditions = [
  {
    code: 1,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 2,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 3,
    icon: {
      day: WiDayCloudy,
      night: WiNightAltCloudy,
    },
  },
  {
    code: 45,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 48,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 51,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 53,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 55,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 56,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 57,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 61,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 63,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 65,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 66,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 67,
    icon: {
      day: WiDaySleet,
      night: WiNightAltSleet,
    },
  },
  {
    code: 71,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 73,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 75,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 77,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 80,
    icon: {
      day: WiDaySprinkle,
      night: WiNightAltSprinkle,
    },
  },
  {
    code: 81,
    icon: {
      day: WiDayShowers,
      night: WiNightAltShowers,
    },
  },
  {
    code: 82,
    icon: {
      day: WiDayStormShowers,
      night: WiNightAltStormShowers,
    },
  },
  {
    code: 85,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 86,
    icon: {
      day: WiDaySnow,
      night: WiNightAltSnow,
    },
  },
  {
    code: 95,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 96,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
    },
  },
  {
    code: 99,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightAltThunderstorm,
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
