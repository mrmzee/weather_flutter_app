/// What the sky does, from a WMO weather code.
enum WeatherCondition {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  rain,
  showers,
  snow,
  storm;

  factory WeatherCondition.fromCode(int code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    45 || 48 => fog,
    >= 51 && <= 57 => drizzle,
    >= 61 && <= 67 => rain,
    >= 71 && <= 77 || 85 || 86 => snow,
    >= 80 && <= 82 => showers,
    >= 95 => storm,
    _ => overcast,
  };
}
