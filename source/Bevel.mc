import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Fake 3D for hands and hubs: light comes from the top-left, so each blade is
// split along its spine into a lit half and a shaded half, discs get a lit and
// a shaded edge, and both cast a soft offset shadow toward the bottom-right.
module Bevel {

    const LIGHT_X = -0.6;     // direction toward the light, screen coordinates
    const LIGHT_Y = -0.8;
    const LIGHTEN = 0.32;     // lit facet, blended toward white
    const DARKEN = 0.42;      // shaded facet, blended toward black
    const SHADOW_X = 0.014;   // shadow offset, fraction of radius
    const SHADOW_Y = 0.024;
    const SHADOW_DEPTH = 0.6; // how far the shadow darkens the background
    const DOME_EDGE = 0.14;   // lit/shaded rim of a disc, fraction of its radius

    function lit(c as Number) as Number {
        return Colors.blend(c, 0xFFFFFF, LIGHTEN);
    }

    function shaded(c as Number) as Number {
        return Colors.blend(c, 0x000000, DARKEN);
    }

    function shadowColor() as Number {
        return Colors.blend(Theme.color(Theme.BG), 0x000000, SHADOW_DEPTH);
    }

    function shadowDx() as Float {
        return Layout.r * SHADOW_X;
    }

    function shadowDy() as Float {
        return Layout.r * SHADOW_Y;
    }

    // Straight-sided blade at (cx, cy) along deg (clockwise from 12), from `from`
    // to `to` along its spine, half-width hw, ending in a short point.
    function flat(dc as Dc, cx as Numeric, cy as Numeric, deg as Float, from as Numeric, to as Numeric,
                  hw as Numeric, point as Float, color as Number) as Void {
        var a = Math.toRadians(deg);
        var dx = Math.sin(a);
        var dy = -Math.cos(a);
        var sh = to - (to > from ? hw * point : 0);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [cx + dx * from - dy * hw, cy + dy * from + dx * hw],
            [cx + dx * sh - dy * hw, cy + dy * sh + dx * hw],
            [cx + dx * to, cy + dy * to],
            [cx + dx * sh + dy * hw, cy + dy * sh - dx * hw],
            [cx + dx * from + dy * hw, cy + dy * from - dx * hw]
        ]);
    }

    // The same blade with a ridge down its spine: the half facing the light is
    // lighter, the other darker.
    function faceted(dc as Dc, cx as Numeric, cy as Numeric, deg as Float, from as Numeric, to as Numeric,
                     hw as Numeric, point as Float, color as Number) as Void {
        var a = Math.toRadians(deg);
        var dx = Math.sin(a);
        var dy = -Math.cos(a);
        var sh = to - (to > from ? hw * point : 0);
        // Outward normal of the "+" side is (-dy, dx).
        var plusLit = (-dy * LIGHT_X + dx * LIGHT_Y) > 0;
        var baseX = cx + dx * from;
        var baseY = cy + dy * from;
        var tipX = cx + dx * to;
        var tipY = cy + dy * to;
        dc.setColor(plusLit ? lit(color) : shaded(color), Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[baseX, baseY], [baseX - dy * hw, baseY + dx * hw],
            [cx + dx * sh - dy * hw, cy + dy * sh + dx * hw], [tipX, tipY]]);
        dc.setColor(plusLit ? shaded(color) : lit(color), Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[baseX, baseY], [baseX + dy * hw, baseY - dx * hw],
            [cx + dx * sh + dy * hw, cy + dy * sh - dx * hw], [tipX, tipY]]);
    }

    // Disc with a lit top-left edge and a shaded bottom-right edge.
    function dome(dc as Dc, cx as Numeric, cy as Numeric, radius as Numeric, color as Number) as Void {
        var o = radius * DOME_EDGE;
        dc.setColor(shaded(color), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + o / 2, cy + o / 2, radius - o / 2);
        dc.setColor(lit(color), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - o / 2, cy - o / 2, radius - o / 2);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, radius - o);
    }
}
