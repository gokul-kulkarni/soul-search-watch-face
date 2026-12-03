import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Analog chronograph: minute track, 5-minute bars and 05-55 numerals round the bezel, two sub-dials at 3 and 9
// (Left/Right pod slots) with their own progress rings, field lines at 12 and 6
// (Top/Bottom pod slots), and bevelled sword hands with a seconds hand while awake.
module StyleAnalog {

    const SUB_X = 0.45;
    const SUB_R = 0.21;
    const SUB_PEN = 0.025;
    const BOTTOM_Y = 0.5;
    const HOUR_LEN = 0.52;
    const MINUTE_LEN = 0.84;
    const HOUR_WIDTH = 0.085;
    const MINUTE_WIDTH = 0.065;
    const BACK = 0.02;            // hand bases stay hidden under the hub
    const RIM = 0.012;            // light edge round each hand and the hub
    const RIM_TINT = 0.5;
    const BODY_TINT = 0.22;       // dark hand body: foreground faintly over the background
    const LUME_START = 0.38;      // bright insert, fractions of the hand length
    const LUME_END = 0.9;
    const LUME_WIDTH = 0.5;       // of the hand width
    const POINT = 1.6;            // tip length, in half-widths
    const HUB_R = 0.07;
    const TRACK_TINT = 0.35;
    const TRACK_IN = 0.93;        // fine minute ticks at the bezel
    const TRACK_OUT = 0.99;
    const MARK_IN = 0.89;         // 5-minute bars
    const MARK_PEN = 0.022;
    const NUMERAL_R = 0.8;        // minute numerals, inside the bars
    const SUB_TINT = 0.22;
    const SECOND_LEN = 0.86;      // past the minute tip, short of the edge tabs at 0.8 scale
    const SECOND_TAIL = 0.16;
    const SECOND_PEN = 0.013;
    const SECOND_WEIGHT = 0.034;  // counterweight bar on the tail

    function draw(dc as Dc) as Void {
        var fg = Theme.color(Theme.FG);
        Dial.minuteTrack(dc, TRACK_IN, TRACK_OUT, Theme.tint(fg, TRACK_TINT));
        Dial.hourMarks(dc, MARK_IN, TRACK_OUT, (Layout.r * MARK_PEN).toNumber(), fg, Theme.color(Theme.ACCENT), []);
        // 15, 30 and 45 sit beside the sub-dials and fields; 12 has its accent bar.
        Dial.minuteNumerals(dc, NUMERAL_R, fg, [15, 30, 45]);
        var c = centers();
        subDial(dc, Settings.slots[Settings.POD_LEFT], c[0][1], c[0][2]);
        subDial(dc, Settings.slots[Settings.POD_RIGHT], c[1][1], c[1][2]);
        StyleHud.inlineCell(dc, Settings.slots[Settings.POD_BOTTOM], c[2][1], c[2][2]);
        StyleHud.inlineCell(dc, Settings.slots[Settings.POD_TOP], c[3][1], c[3][2]);
        drawHands(dc, Theme.color(Theme.HOUR), Theme.color(Theme.MINUTE), Theme.color(Theme.ACCENT), true, 1.0);
    }

    // Small dial: tinted track ring, progress arc from 12 o'clock, icon over value.
    function subDial(dc as Dc, field as Number, x as Numeric, y as Numeric) as Void {
        if (field == Fields.NONE) {
            return;
        }
        var r = Layout.r * SUB_R;
        var n = Fields.numeric(field);
        var color = FieldStyle.tint(field, n);
        var pen = (Layout.r * SUB_PEN).toNumber();
        Gauge.ring(dc, x, y, r, pen, Theme.tint(color, SUB_TINT));
        var frac = FieldStyle.progress(field, n);
        if (frac != null && frac > 0.0) {
            Gauge.gradArc(dc, x, y, r, pen, 90, 90 - 360 * (frac > 1.0 ? 1.0 : frac), color);
        }
        Icons.draw(dc, field, x, y - r * 0.4, Layout.r * 0.09, color, frac);
        var text = FieldStyle.format(field, n);
        dc.setColor(Theme.color(Theme.FG), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + r * 0.3, FieldStyle.fitFont(dc, text, r * 1.7), text, Text.CENTER);
    }

    // Sword hands: a dark body with a light rim and a bright insert toward the
    // tip in the hour/minute colour, over a layered hub. Always-on draws plain
    // dim silhouettes. scale shrinks length and width together (1.0 = full size).
    function drawHands(dc as Dc, hourColor as Number, minuteColor as Number, capColor as Number,
                       rich as Boolean, scale as Float) as Void {
        var t = System.getClockTime();
        var minuteDeg = t.min * 6.0;
        var hourDeg = (t.hour % 12) * 30.0 + t.min * 0.5;
        var r = Layout.r * scale;
        if (rich) {
            swordHand(dc, hourDeg, r * HOUR_LEN, r * HOUR_WIDTH, hourColor);
            swordHand(dc, minuteDeg, r * MINUTE_LEN, r * MINUTE_WIDTH, minuteColor);
            hub(dc, capColor);
            return;
        }
        blade(dc, hourDeg, -r * BACK, r * HOUR_LEN, r * HOUR_WIDTH / 2, hourColor);
        blade(dc, minuteDeg, -r * BACK, r * MINUTE_LEN, r * MINUTE_WIDTH / 2, minuteColor);
        dc.setColor(capColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(Layout.cx, Layout.cy, Layout.r * 0.045);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(Layout.cx, Layout.cy, Layout.r * 0.018);
    }

    function swordHand(dc as Dc, deg as Float, len as Numeric, width as Numeric, lume as Number) as Void {
        var fg = Theme.color(Theme.FG);
        var rim = Layout.r * RIM;
        var back = Layout.r * BACK;
        var cx = Layout.cx;
        var cy = Layout.cy;
        var outer = width / 2 + rim;
        Bevel.flat(dc, cx + Bevel.shadowDx(), cy + Bevel.shadowDy(), deg, -back - rim, len + rim * 1.6,
            outer, POINT, Bevel.shadowColor());
        Bevel.faceted(dc, cx, cy, deg, -back - rim, len + rim * 1.6, outer, POINT, Theme.tint(fg, RIM_TINT));
        Bevel.faceted(dc, cx, cy, deg, -back, len, width / 2, POINT, Theme.tint(fg, BODY_TINT));
        Bevel.faceted(dc, cx, cy, deg, len * LUME_START, len * LUME_END, width / 2 * LUME_WIDTH, POINT, lume);
    }

    // Domed hub: shadow, light rim, dark body, accent ring, dark centre.
    function hub(dc as Dc, accent as Number) as Void {
        var fg = Theme.color(Theme.FG);
        var r = Layout.r;
        var cx = Layout.cx;
        var cy = Layout.cy;
        dc.setColor(Bevel.shadowColor(), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx + Bevel.shadowDx(), cy + Bevel.shadowDy(), r * HUB_R);
        Bevel.dome(dc, cx, cy, r * HUB_R, Theme.tint(fg, RIM_TINT));
        Bevel.dome(dc, cx, cy, r * (HUB_R - RIM), Theme.tint(fg, BODY_TINT));
        Bevel.dome(dc, cx, cy, r * 0.03, accent);
        dc.setColor(Theme.color(Theme.BG), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r * 0.012);
    }

    // Thin accent seconds hand with a heavy counterweight on its tail, over the
    // hub. Drawn only while the watch is awake (it redraws every second then).
    function drawSeconds(dc as Dc, scale as Float) as Void {
        var r = Layout.r * scale;
        var deg = System.getClockTime().sec * 6.0;
        var accent = Theme.color(Theme.ACCENT);
        var cx = Layout.cx;
        var cy = Layout.cy;
        var needle = Layout.r * SECOND_PEN / 2;
        var weight = Layout.r * SECOND_WEIGHT / 2;
        var sx = cx + Bevel.shadowDx();
        var sy = cy + Bevel.shadowDy();
        var shadow = Bevel.shadowColor();
        Bevel.flat(dc, sx, sy, deg, -r * SECOND_TAIL, r * SECOND_LEN, needle, POINT, shadow);
        Bevel.flat(dc, sx, sy, deg, -r * SECOND_TAIL, -r * 0.05, weight, POINT, shadow);
        Bevel.flat(dc, cx, cy, deg, -r * SECOND_TAIL, r * SECOND_LEN, needle, POINT, accent);
        Bevel.faceted(dc, cx, cy, deg, -r * SECOND_TAIL, -r * 0.05, weight, POINT, accent);
        Bevel.dome(dc, cx, cy, Layout.r * 0.034, accent);
        dc.setColor(Theme.color(Theme.BG), Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, Layout.r * 0.012);
    }

    function blade(dc as Dc, deg as Float, from as Numeric, to as Numeric, hw as Numeric,
                   color as Number) as Void {
        Bevel.flat(dc, Layout.cx, Layout.cy, deg, from, to, hw, POINT, color);
    }

    // Always-on: dim hands and twelve hour dots, the dots nudged each minute.
    function drawLowPower(dc as Dc) as Void {
        LowPower.clear(dc);
        var s = LowPower.shift();
        var r = Layout.r;
        dc.setColor(LowPower.DIM, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 12; i++) {
            var deg = 90 - i * 30;
            dc.fillCircle(Geometry.x(Layout.cx, r * 0.9, deg) + s[0], Geometry.y(Layout.cy, r * 0.9, deg) + s[1], r * 0.02);
        }
        drawHands(dc, LowPower.HOUR_COLOR, LowPower.MINUTE_COLOR, LowPower.DIM, false, 1.0);
    }

    function centers() as Array<Array<Numeric>> {
        var r = Layout.r;
        return [
            [Settings.POD_LEFT, Layout.cx - r * SUB_X, Layout.cy],
            [Settings.POD_RIGHT, Layout.cx + r * SUB_X, Layout.cy],
            [Settings.POD_BOTTOM, Layout.cx, Layout.cy + r * BOTTOM_Y],
            [Settings.POD_TOP, Layout.cx, Layout.cy - r * BOTTOM_Y]
        ] as Array<Array<Numeric>>;
    }
}
