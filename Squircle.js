// SVG contours sampled from Hyprland's superellipse: |x/rx|^p + |y/ry|^p = 1.
// Corners run clockwise, starting with top-right.
function boundary(x, y, w, h, rx, ry, power, edges) {
  const [t, r, b, l] = edges
  const radiiX = [rx - r, rx - r, rx - l, rx - l]
  const radiiY = [ry - t, ry - b, ry - b, ry - t]
  const east = x + w
  const south = y + h
  const vertices = [[east, y], [east, south], [x, south], [x, y]]
  const exponent = 2 / power
  return vertices.map(([vx, vy], i) => {
    const a = Math.max(0, radiiX[i])
    const b = Math.max(0, radiiY[i])
    if (a === 0 || b === 0) return [point(vx, vy)]
    const sx = i < 2 ? 1 : -1
    const sy = i === 1 || i === 2 ? 1 : -1
    const cx = vx - sx * a
    const cy = vy - sy * b
    const samples = []
    for (let j = 0; j <= 16; j++) {
      const angle = (i % 2 === 0 ? j : 16 - j) * Math.PI / 32
      const u = angle === 0 ? 0 : Math.pow(Math.sin(angle), exponent)
      const v = angle === Math.PI / 2 ? 0 : Math.pow(Math.cos(angle), exponent)
      samples.push(point(cx + sx * a * u, cy + sy * b * v))
    }
    return samples
  })
}

function point(x, y) { return x.toFixed(3) + ' ' + y.toFixed(3) }
function contour(points) { return 'M ' + points.join(' L ') + ' Z' }

function paths(w, h, rx, ry, power, widths) {
  if (w <= 0 || h <= 0) return { fill: '', border: '' }
  const scale = Math.min(1, w / (2 * rx), h / (2 * ry))
  rx *= scale
  ry *= scale
  const outer = boundary(0, 0, w, h, rx, ry, power, [0, 0, 0, 0])
  const fill = contour([].concat(...outer))
  const [t, r, b, l] = widths
  if (!widths.some(v => v > 0)) return { fill, border: '' }
  const iw = w - l - r
  const ih = h - t - b
  if (iw <= 0 || ih <= 0 || Math.max(0, rx - l) + Math.max(0, rx - r) > iw
      || Math.max(0, ry - t) + Math.max(0, ry - b) > ih)
    return { fill, border: fill }

  const inner = boundary(l, t, iw, ih, rx, ry, power, widths)
  if (widths.every(v => v > 0))
    return { fill, border: fill + ' ' + contour([].concat(...inner).reverse()) }

  // For missing sides, join only the enabled runs. This avoids a coincident
  // inner and outer edge in the winding path.
  const runs = []
  for (let i = 0; i < 4; i++) {
    const previous = (i + 3) % 4
    if (widths[i] <= 0 || widths[previous] > 0) continue
    const outside = outer[previous].slice()
    const inside = inner[previous].slice()
    for (let k = i; widths[k] > 0; k = (k + 1) % 4) {
      outside.push(...outer[k])
      inside.push(...inner[k])
    }
    runs.push(contour(outside.concat(inside.reverse())))
  }
  return { fill, border: runs.join(' ') }
}
