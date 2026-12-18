within OpenIPSL.Electrical.Loads.PSSE;
model Load "PSS/E Load"
  extends BaseClasses.baseLoad;
equation
  p.ir = S_Y.re*p.vr + S_Y.im*p.vi + kIv*(S_I.re*p.vr + S_I.im*p.vi) + kPv*(S_P.re*p.vr + S_P.im*p.vi);
  p.ii = S_Y.re*p.vi - S_Y.im*p.vr + kIv*(S_I.re*p.vi - S_I.im*p.vr) + kPv*(S_P.re*p.vi - S_P.im*p.vr);
  annotation (Documentation(info="<html>
<p>The PSS&reg;E load with a constant power, a constant current and a constant admittance part.</p>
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
end Load;
