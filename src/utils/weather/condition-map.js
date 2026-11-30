// Code primarely based on Flame's ConditionMap class
// https://github.com/pawelmalak/flame/blob/master/client/src/components/UI/Icons/WeatherIcon/IconMapping.ts

import {
  WiDayCloudy,
  WiDayFog,
  WiDayHail,
  WiDayRain,
  WiDayRainMix,
  WiDaySleet,
  WiDaySnow,
  WiDaySunny,
  WiDayThunderstorm,
  WiNightClear,
  WiNightCloudy,
  WiNightFog,
  WiNightHail,
  WiNightPartlyCloudy,
  WiNightRain,
  WiNightRainMix,
  WiNightSleet,
  WiNightSnow,
  WiNightThunderstorm,
} from "react-icons/wi";

const conditions = [
  {
    code: 1000,
    icon: {
      day: WiDaySunny,
      night: WiNightClear,
    },
  },
  {
    code: 1003,
    icon: {
      day: WiDayCloudy,
      night: WiNightPartlyCloudy,
    },
  },
  {
    code: 1006,
    icon: {
      day: WiDayCloudy,
      night: WiNightCloudy,
    },
  },
  {
    code: 1009,
    icon: {
      day: WiDayCloudy,
      night: WiNightCloudy,
    },
  },
  {
    code: 1030,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 1063,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1066,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1069,
    icon: {
      day: WiDayRainMix,
      night: WiNightRainMix,
    },
  },
  {
    code: 1072,
    icon: {
      day: WiDaySleet,
      night: WiNightSleet,
    },
  },
  {
    code: 1087,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightThunderstorm,
    },
  },
  {
    code: 1114,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1117,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1135,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 1147,
    icon: {
      day: WiDayFog,
      night: WiNightFog,
    },
  },
  {
    code: 1150,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1153,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1168,
    icon: {
      day: WiDaySleet,
      night: WiNightSleet,
    },
  },
  {
    code: 1171,
    icon: {
      day: WiDaySleet,
      night: WiNightSleet,
    },
  },
  {
    code: 1180,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1183,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1186,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1189,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1192,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1195,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1198,
    icon: {
      day: WiDaySleet,
      night: WiNightSleet,
    },
  },
  {
    code: 1201,
    icon: {
      day: WiDaySleet,
      night: WiNightSleet,
    },
  },
  {
    code: 1204,
    icon: {
      day: WiDayRainMix,
      night: WiNightRainMix,
    },
  },
  {
    code: 1207,
    icon: {
      day: WiDayRainMix,
      night: WiNightRainMix,
    },
  },
  {
    code: 1210,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1213,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1216,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1219,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1222,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1225,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1237,
    icon: {
      day: WiDayHail,
      night: WiNightHail,
    },
  },
  {
    code: 1240,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1243,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1246,
    icon: {
      day: WiDayRain,
      night: WiNightRain,
    },
  },
  {
    code: 1249,
    icon: {
      day: WiDayRainMix,
      night: WiNightRainMix,
    },
  },
  {
    code: 1252,
    icon: {
      day: WiDayRainMix,
      night: WiNightRainMix,
    },
  },
  {
    code: 1255,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1258,
    icon: {
      day: WiDaySnow,
      night: WiNightSnow,
    },
  },
  {
    code: 1261,
    icon: {
      day: WiDayHail,
      night: WiNightHail,
    },
  },
  {
    code: 1264,
    icon: {
      day: WiDayHail,
      night: WiNightHail,
    },
  },
  {
    code: 1273,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightThunderstorm,
    },
  },
  {
    code: 1276,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightThunderstorm,
    },
  },
  {
    code: 1279,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightThunderstorm,
    },
  },
  {
    code: 1282,
    icon: {
      day: WiDayThunderstorm,
      night: WiNightThunderstorm,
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
