import Toybox.Graphics;
import Toybox.Lang;

// Classic Analog: Classic's 4 edge tabs and gradient arcs, with analog hands
// in the centre (sized to stay inside the tabs), arcs and hour dots on the rim and a
// small date window toward 3 o'clock.
module StyleClassicAnalog {

    const HAND_SCALE = 0.8;      // of the full Analog hands, so the minute tip clears the tabs
    const DOT_SIZE = 0.016;
    const DOT_TINT = 0.85;
    const DATE_X = 0.4;          // date window centre, right of the hub
    const DATE_SIZE = 0.24;      // side of the square
    const DATE_CORNER = 0.05;
    const DATE_FILL = 0.18;      // accent tint inside the window
    const DATE_BORDER = 0.6;

    function draw(dc as Dc) as Void {
        StyleClassic.drawArcs(dc, [0, 1, 2, 3]);
        StyleClassic.drawPods(dc, Layout.POD_DISTANCE, Layout.POD_RADIUS);
        drawHourDots(dc);
        drawDate(dc);
        StyleAnalog.drawHands(dc, Theme.color(Theme.HOUR), Theme.color(Theme.MINUTE),
            Theme.color(Theme.ACCENT), true, HAND_SCALE);
    }

    // A dot at each hour, set into the arcs on the rim; 12, 3, 6 and 9 sit under the tabs.
    function drawHourDots(dc as Dc) as Void {
        var r = Layout.r;
        var dr = r * (1 - Gauge.RIM_INSET);
        dc.setColor(Theme.tint(Theme.color(Theme.FG), DOT_TINT), Graphics.COLOR_TRANSPARENT);
        for (var h = 0; h < 12; h++) {
            if (h % 3 != 0) {
                var deg = 90 - h * 30;
                dc.fillCircle(Geometry.x(Layout.cx, dr, deg), Geometry.y(Layout.cy, dr, deg), r * DOT_SIZE);
            }
        }
    }

    // Rounded square with the day of the month, tinted with the accent.
    function drawDate(dc as Dc) as Void {
        var r = Layout.r;
        var side = r * DATE_SIZE;
        var x = Layout.cx + r * DATE_X;
        var y = Layout.cy;
        var accent = Theme.color(Theme.ACCENT);
        var left = x - side / 2;
        var top = y - side / 2;
        dc.setColor(Theme.tint(accent, DATE_FILL), Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(left, top, side, side, r * DATE_CORNER);
        dc.setPenWidth(2);
        dc.setColor(Theme.tint(accent, DATE_BORDER), Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(left, top, side, side, r * DATE_CORNER);
        dc.setPenWidth(1);
        var text = Clock.dayOfMonth();
        dc.setColor(Theme.color(Theme.FG), Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, FieldStyle.fitFont(dc, text, side * 0.85), text, Text.CENTER);
    }
}
