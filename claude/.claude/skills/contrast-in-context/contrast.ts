#!/usr/bin/env bun
type RGB = [number, number, number];
type Color = string | { mix: string; over: string; alpha: number };
type Role = 'text' | 'large-text' | 'icon' | 'boundary' | 'standout' | 'distinct';
type Check = { name: string; color: string; surface: string; neighbors?: string[]; role: Role };
type Spec = { themes: Record<string, Record<string, Color>>; checks: Check[] };

const targets: Record<Role, number> = {
  text: 4.5,
  'large-text': 3,
  icon: 3,
  boundary: 2,
  standout: 3,
  distinct: 1.3,
};

function oklch(l: number, c: number, h: number): RGB {
  const a = c * Math.cos((h * Math.PI) / 180);
  const b = c * Math.sin((h * Math.PI) / 180);
  const L = (l + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const M = (l - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const S = (l - 0.0894841775 * a - 1.291485548 * b) ** 3;
  const linear = [
    4.0767416621 * L - 3.3077115913 * M + 0.2309699292 * S,
    -1.2684380046 * L + 2.6097574011 * M - 0.3413193965 * S,
    -0.0041960863 * L - 0.7034186147 * M + 1.707614701 * S,
  ];
  return linear.map((x) => {
    const v = Math.min(1, Math.max(0, x));
    return v <= 0.0031308 ? 12.92 * v : 1.055 * v ** (1 / 2.4) - 0.055;
  }) as RGB;
}

function parse(value: string): RGB {
  const ok = value.match(/oklch\(\s*([\d.]+)%?\s+([\d.]+)\s+([\d.]+)/);
  if (ok) {
    const l = Number(ok[1]);
    return oklch(value.includes('%') ? l / 100 : l, Number(ok[2]), Number(ok[3]));
  }
  const hex = value.replace('#', '');
  if (/^[\da-f]{6}$/i.test(hex)) return [0, 2, 4].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255) as RGB;
  throw new Error(`Cannot read color "${value}". Use oklch(l c h) or #rrggbb.`);
}

const luminance = (c: RGB) => {
  const [r, g, b] = c.map((v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r! + 0.7152 * g! + 0.0722 * b!;
};
const ratio = (a: RGB, b: RGB) => {
  const [hi, lo] = [luminance(a), luminance(b)].toSorted((x, y) => y - x);
  return (hi! + 0.05) / (lo! + 0.05);
};

function resolver(tokens: Record<string, Color>) {
  const cache = new Map<string, RGB>();
  const get = (name: string): RGB => {
    const hit = cache.get(name);
    if (hit) return hit;
    const value = tokens[name] ?? name;
    // Browsers composite alpha in gamma-encoded sRGB.
    const rgb =
      typeof value === 'string'
        ? parse(value)
        : (get(value.mix).map((v, i) => v * value.alpha + get(value.over)[i]! * (1 - value.alpha)) as RGB);
    cache.set(name, rgb);
    return rgb;
  };
  return get;
}

const spec: Spec = await Bun.file(Bun.argv[2] ?? 'contrast.json').json();
let failed = 0;

for (const [theme, tokens] of Object.entries(spec.themes)) {
  const get = resolver(tokens);
  console.log(`\n## ${theme}`);
  for (const check of spec.checks) {
    const color = get(check.color);
    const onSurface = ratio(color, get(check.surface));
    const need = targets[check.role];
    const notes: string[] = [];
    let ok = check.role === 'distinct' ? true : onSurface >= need;

    for (const neighbor of check.neighbors ?? []) {
      const n = get(neighbor);
      const apart = ratio(color, n);
      const neighborOnSurface = ratio(n, get(check.surface));
      if (check.role === 'standout' && onSurface < neighborOnSurface) {
        ok = false;
        notes.push(`quieter than ${neighbor} (${neighborOnSurface.toFixed(2)})`);
      }
      if (check.role === 'distinct' && apart < need) {
        ok = false;
        notes.push(`only hue separates it from ${neighbor} (${apart.toFixed(2)})`);
      }
      notes.push(`vs ${neighbor} ${apart.toFixed(2)}`);
    }

    if (!ok) failed += 1;
    console.log(
      `${ok ? 'pass' : 'FAIL'}  ${check.name.padEnd(28)} ${check.role.padEnd(10)} on ${check.surface} ${onSurface.toFixed(2)} (need ${need})  ${notes.join(' · ')}`,
    );
  }
}

process.exit(failed > 0 ? 1 : 0);
export {};
