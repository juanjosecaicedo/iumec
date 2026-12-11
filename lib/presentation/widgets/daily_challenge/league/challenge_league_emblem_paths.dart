// Emblem drawings on a 64 × 64 grid, the same as the design's.

/// The shield of divisions 3 to 6.
const leagueShieldPath = 'M32 4 L56 12 V30 C56 46 45 56 32 60 C19 56 8 46 8 30 V12 Z';

/// Stroked lines of each division's drawing (1 Semilla … 6 Corona).
const leagueIconPaths = <List<String>>[
  [
    'M32 17 C40 25 42 33 38 39 C35 43 29 43 26 39 C22 33 24 25 32 17Z',
    'M32 25 V39',
    'M19 47 H45',
  ],
  [
    'M32 47 V30',
    'M32 33 C24 33 20 28 20 22 C27 22 32 26 32 33Z',
    'M32 29 C33 23 38 19 44 19 C44 25 40 29 32 29Z',
    'M21 47 H43',
  ],
  [
    'M32 48 V17',
    'M32 18 C30 15 30 12 32 9 C34 12 34 15 32 18Z',
    'M32 25 C28 25 25 22 25 19 C29 19 32 21 32 25Z',
    'M32 25 C36 25 39 22 39 19 C35 19 32 21 32 25Z',
    'M32 32 C28 32 25 29 25 26 C29 26 32 28 32 32Z',
    'M32 32 C36 32 39 29 39 26 C35 26 32 28 32 32Z',
    'M32 39 C28 39 25 36 25 33 C29 33 32 35 32 39Z',
    'M32 39 C36 39 39 36 39 33 C35 33 32 35 32 39Z',
  ],
  [
    'M19 45 C27 38 35 30 45 19',
    'M27 38 C23 34 22 30 23 27 C27 29 28 33 27 38Z',
    'M33 31 C37 29 40 30 42 33 C38 35 35 34 33 31Z',
    'M38 26 C36 22 37 19 39 17 C41 20 40 23 38 26Z',
  ],
  [
    'M32 13 L40 23 H35.5 L43 32 H37.5 L46 42 H18 L26.5 32 H21 L28.5 23 H24 Z',
    'M32 42 V49',
  ],
  [
    'M19 42 L17 23 L25.5 30 L32 18 L38.5 30 L47 23 L45 42 Z',
    'M19 47 H45',
  ],
];

/// Filled dots of each drawing: x, y, radius.
const leagueIconDots = <List<(double, double, double)>>[
  [],
  [],
  [],
  [(25.0, 44.0, 2.6), (35.0, 38.0, 2.6)],
  [],
  [(32.0, 34.0, 2.4)],
];

/// The star above the crown.
const leagueStarPath = 'M32 1 L34 5 L38.5 5.4 L35 8.3 L36.2 12.6 L32 10.2 L27.8 12.6 L29 8.3 L25.5 5.4 L30 5 Z';
