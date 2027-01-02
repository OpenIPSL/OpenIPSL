within OpenIPSL.Electrical.Machines.PSAT;
model Order2 "Second Order Synchronous Machine with Inputs and Outputs"
  extends OpenIPSL.Icons.VerifiedModelPSAT;
  extends BaseClasses.baseMachine(vf(start=vf00), xq0=x1d);
protected
  parameter Real K=1/(ra^2 + x1d^2) "a constant for scaling";
  parameter Real c1=ra*K "scaled ra";
  parameter Real c2=x1d*K "scaled x'd";
  parameter Real c3=x1d*K "scaled x'd";
  parameter Types.PerUnit vf00=V_MBtoSB*(vq0 + ra*iq0 + x1d*id0) "Initial value (SB)";
equation
  id = -c1*vd - c3*vq + vf_MB*c3;
  iq = c2*vd - c1*vq + vf_MB*c1;
  vf0 = vf00;
  annotation (Documentation(info="<html>
<h4>Verification</h4>
<p>Verified against PSAT 2.1.11 (the teal frame of <a href=\"modelica://OpenIPSL.Icons.VerifiedModelPSAT\">VerifiedModelPSAT</a>; see <a href=\"modelica://OpenIPSL.UsersGuide.Testing\">UsersGuide.Testing</a>): in the PSAT unit tests on the single-machine network of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, with constant field voltage and mechanical power: a fault and a line opened and closed again, and small and large steps of the mechanical power and of the field voltage, in Dymola, OpenModelica and System Modeler. Library tests: <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order2test2\">Order2test2</a>, <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order2test2_perturbation\">Order2test2_perturbation</a>. Not modelled, and so not compared: the magnetic saturation of the machine, the feedback gains <code>K_omega</code> and <code>K_P</code> of PSAT, and the centre of inertia. The equation for <code>D = 0</code> is run in no unit test, but in the PSAT 2.1.11 example <code>d_009_fault</code>, which matches PSAT in the three tools.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSAT Manual 2.1.8</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td>2026-12-28</td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Joan Russinol, KTH Royal Institute of Technology</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"), Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={Text(
          origin={0,60},
          extent={{-60,-20},{60,20}},
          textColor={28,108,200},
          textString="Order II")}));
end Order2;
