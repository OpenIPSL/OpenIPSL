within OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1;
block TrackingIntegrator "Integrator of the GGOV1 and GGOV1DU PI controllers, tracking the low value select"
  parameter Types.PerUnit Kp "Proportional gain of the PI controller";
  parameter Types.TimeAging Ki "Integral gain of the PI controller";
  parameter Types.PerUnit Vmax "Maximum valve position limit";
  parameter Types.PerUnit Vmin "Minimum valve position limit";
  parameter Types.PerUnit y_start "Initial value of the integrator";
  Modelica.Blocks.Interfaces.RealInput e "Control error" annotation (
    Placement(transformation(extent = {{-140, 40}, {-100, 80}})));
  Modelica.Blocks.Interfaces.RealInput fsr "Low value select output, after the valve position limits" annotation (
    Placement(transformation(extent = {{-140, -80}, {-100, -40}})));
  Modelica.Blocks.Interfaces.RealOutput y "Integrator output" annotation (
    Placement(transformation(extent = {{100, -10}, {120, 10}})));
  Modelica.Blocks.Continuous.LimIntegrator integrator(
    k = 1,
    outMax = if Kp > 0 then C.inf else Vmax,
    outMin = if Kp > 0 then -C.inf else Vmin,
    initType = Modelica.Blocks.Types.Init.InitialOutput,
    y_start = y_start) "Held between Vmin and Vmax when Kp = 0" annotation (
    Placement(transformation(extent = {{20, -10}, {40, 10}})));
equation
  integrator.u = if Kp > 0 then Ki/Kp*(fsr - integrator.y) else Ki*e
    "Tracks the low value select with the time constant Kp/Ki; a plain integrator of the error when Kp = 0";
  connect(integrator.y, y) annotation (
    Line(points = {{41, 0}, {110, 0}}, color = {0, 0, 127}));
  annotation (
    Icon(graphics={Rectangle(lineColor = {0, 0, 255}, extent = {{-100, 100}, {100, -100}}),
        Text(textColor = {28, 108, 200}, extent = {{-90, 75}, {-50, 45}}, textString = "e"),
        Text(textColor = {28, 108, 200}, extent = {{-90, -45}, {-40, -75}}, textString = "fsr"),
        Text(textColor = {28, 108, 200}, extent = {{-40, 40}, {80, -40}}, textString = "1/s"),
        Text(textColor = {0, 0, 255}, extent = {{-100, 140}, {100, 100}}, textString = "%name")}),
    Diagram(graphics={Text(textColor = {28, 108, 200}, extent = {{-86, 20}, {10, -20}}, horizontalAlignment = TextAlignment.Left,
          textString = "Kp > 0:  u = Ki/Kp*(fsr - y)
Kp = 0:  u = Ki*e")}),
    Documentation(info = "<html>
<p>
Integrator of the two PI controllers of GGOV1 and GGOV1DU: the speed governor (<code>Kpgov</code>, <code>Kigov</code>)
and the load limiter (<code>Kpload</code>, <code>Kiload</code>). The low value select passes only the smallest of the
controller outputs on to the valve, <code>fsr</code>, and the integrator of each controller follows it:
</p>
<blockquote>
<p>
d<code>y</code>/dt = <code>Ki</code>/<code>Kp</code> (<code>fsr</code> - <code>y</code>)
</p>
</blockquote>
<p>
When the controller is the one selected, <code>fsr = Kp e + y</code> and the equation is that of a PI controller,
d<code>y</code>/dt = <code>Ki e</code>. When another controller is selected, the integrator follows that one's
output instead of winding up.
</p>
<p>
With <code>Kp = 0</code> there is no tracking: the block integrates <code>Ki e</code>, held between <code>Vmin</code> and
<code>Vmax</code>.
</p>
<p>
Both forms are those of PSS&reg;E 36.2, found by comparing its integrator states with the two equations.
</p>
</html>", revisions = "<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E 36.2</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-12</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/lvanfretti\">@lvanfretti</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end TrackingIntegrator;
