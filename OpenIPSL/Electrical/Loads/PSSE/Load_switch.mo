within OpenIPSL.Electrical.Loads.PSSE;
model Load_switch "PSS/E Load"
  extends OpenIPSL.Electrical.Loads.PSSE.BaseClasses.baseLoad;
  parameter Types.Time t1 "Time of switching on";
  parameter Types.Time t2 "Time of switching off";
equation
  if time >= t1 and time < t2 then
    p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*(S_P.re*p.vr + S_P.im*p.vi);
    p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*(S_P.re*p.vi - S_P.im*p.vr);
  else
    p.ir = 0;
    p.ii = 0;
  end if;
  annotation (Documentation(info="<html>
<p>The PSS&reg;E load connected from <code>t1</code> to <code>t2</code>; it draws no current outside that time.</p>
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
end Load_switch;
