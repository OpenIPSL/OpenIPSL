within OpenIPSL.Electrical.Loads.PSSE;
model Load_variation "PSS/E Load with variation"
  extends BaseClasses.baseLoad;
  parameter Types.PerUnit d_P "Active Load Variation";
  parameter Types.Time t1 "Time of Load Variation";
  parameter Types.Time d_t "Time duration of load variation";
protected
  parameter Real PF=if q0 <= C.eps then 1 else p0/q0 "Ration between active and reactive power; Not Power Factor";
  parameter Types.PerUnit d_Q=(p0 + d_P)/PF - q0;
equation
  if time >= t1 and time < t1 + d_t then
    p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*((S_P.re + d_P)*p.vr + (S_P.im + d_Q)*p.vi);
    p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*((S_P.re + d_P)*p.vi - (S_P.im + d_Q)*p.vr);
  else
    p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*(S_P.re*p.vr + S_P.im*p.vi);
    p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*(S_P.re*p.vi - S_P.im*p.vr);
  end if;
  annotation (Documentation(info="<html>
<p>The PSS&reg;E load whose constant power part is raised by <code>d_P</code> from <code>t1</code> for <code>d_t</code> seconds. Its
reactive power is raised by <code>d_P*q0/p0</code>, with <code>p0</code> and <code>q0</code> the initial active and
reactive power of the load; when <code>q0</code> is zero or negative, it is raised by <code>p0 + d_P - q0</code>
instead, so that the reactive power drawn at 1 pu equals the raised active power.</p>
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
end Load_variation;
