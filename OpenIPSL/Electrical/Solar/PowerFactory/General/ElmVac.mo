within OpenIPSL.Electrical.Solar.PowerFactory.General;
model ElmVac "Controllable voltage source"
  extends OpenIPSL.Electrical.Essentials.pfComponent(
    final enabledisplayPF=false,
    final enablefn=true,
    final enableV_b=false,
    final enableangle_0=true,
    final enablev_0=true,
    final enableQ_0=false,
    final enableP_0=false,
    final enableS_b=true);
  Types.PerUnit P;
  Types.PerUnit Q;
  Types.Angle phiu;
  Modelica.Blocks.Interfaces.RealInput f0 "Frequency, in per unit of fn" annotation (
    Placement(transformation(origin = {-100, 50}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-104, 40}, extent = {{-12, -12}, {12, 12}})));
  Modelica.Blocks.Interfaces.RealInput v(start=v_0) annotation (
    Placement(transformation(origin = {-100, -50}, extent = {{-20, -20}, {20, 20}}), iconTransformation(origin = {-104, -40}, extent = {{-12, -12}, {12, 12}})));
  OpenIPSL.Interfaces.PwPin p annotation (
    Placement(transformation(origin = {110, 0}, extent = {{-10, -10}, {10, 10}}), iconTransformation(origin = {110, 0}, extent = {{-10, -10}, {10, 10}})));
initial equation
  phiu = angle_0;
equation
  der(phiu) = 2*C.pi*fn*(f0 - 1);
  p.vr = v*cos(phiu);
  p.vi = v*sin(phiu);
  -P = p.vr * p.ir + p.vi * p.ii;
  -Q = p.vi * p.ir - p.vr * p.ii;
annotation (
    Icon(graphics={ Ellipse(lineColor = {118, 18, 62},fillColor = {255, 255, 255}, fillPattern = FillPattern.Solid, extent = {{-100, 100}, {100, -100}}, endAngle = 360), Line(origin = {-5.53254, -0.428994}, points = {{-40, 0}, {-20, 20}, {20, -20}, {40, 0}, {40, 0}}), Text(origin = {0, -10}, textColor = {0, 0, 255}, extent = {{-100, 150}, {100, 110}}, textString = "%name")}),
Documentation(info="<html>
<p>
Controllable voltage source with frequency and voltage as inputs, both in per unit.
</p>
<p>
The angle is that against a system at the nominal frequency <code>fn</code>, so it stands still at <code>f0 = 1</code>.
</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Model Name</p></td>
<td><p>ElmVac</p></td>
</tr>
<tr>
<td><p>Reference</p></td>
<td><p>PowerFactory Manual</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-28 by <a href=\"https://github.com/hubertus65\">@hubertus65</a>, see Revisions (before: January 2021)</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-28: at <code>fn=60</code> the angle no longer drifts. The equation had <code>f0 - fn/50</code>, which is right only at 50 Hz.</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/tinrabuzin\">@tinrabuzin</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
<tr>
<td><p>Model Verification</p></td>
<td><p>This model has been verified against PowerFactory.</p></td>
</tr>
</table>
</html>"));
end ElmVac;
