within OpenIPSL.Electrical.Loads.PSSE;
model Load_ExtInput "PSS/E Load with variation"
  extends OpenIPSL.Electrical.Loads.PSSE.BaseClasses.baseLoad;
  parameter Types.PerUnit d_P "Active Load Variation";
  parameter Types.Time t1 "Time of Load Variation";
  parameter Types.Time d_t "Time duration of load variation";
protected
  parameter Real PF=if q0 <= C.eps then 1 else p0/q0 "Ration between active and reactive power; Not Power Factor";
  parameter Types.PerUnit d_Q=(p0 + d_P)/PF - q0;
public
  Modelica.Blocks.Interfaces.RealInput u annotation (Placement(transformation(
          extent={{48,16},{88,56}}), iconTransformation(extent={{-100,36},{-62,
            74}})));
equation
  if time >= t1 and time <= t1 + d_t then
    p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*((S_P.re + d_P + u)*p.vr + (S_P.im + d_Q)*p.vi);
    p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*((S_P.re + d_P + u)*p.vi - (S_P.im + d_Q)*p.vr);
  else
    p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*((S_P.re + u)*p.vr + S_P.im*p.vi);
    p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*((S_P.re + u)*p.vi - S_P.im*p.vr);
  end if;
  annotation (
    Documentation(info="<html>
<p>The PSS&reg;E load with an input <code>u</code>, an active power in pu on the system base that is added to the constant
power part and follows its characteristic at low voltage. The constant power part is also raised by <code>d_P</code> from
<code>t1</code> for <code>d_t</code> seconds, and its constant reactive power part by
<code>d_Q = (p0 + d_P)/PF - q0</code>, with <code>p0</code> and <code>q0</code> the active and reactive power of the load
at <code>v_0</code> and <code>PF = p0/q0</code>, or <code>PF = 1</code> when <code>q0 &lt;= Modelica.Constants.eps</code>.
The input <code>u</code> changes the active power only.</p>
<p>The equations and the characteristic at low voltage are described in
<a href=\"modelica://OpenIPSL.Electrical.Loads.PSSE.BaseClasses.baseLoad\">BaseClasses.baseLoad</a>.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td>PSS&reg;E Manual</td>
</tr>
<tr>
<td><p>Last update</p></td>
<td> </td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Mengjia Zhang, KTH Royal Institute of Technology</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end Load_ExtInput;
