within OpenIPSL.Electrical.Machines.PSAT;
model Order4 "Fourth Order Synchronous Machine with Inputs and Outputs"
  extends OpenIPSL.Icons.VerifiedModelPSAT;
  extends BaseClasses.baseMachine(vf(start=vf00), xq0=xq);
  parameter Types.PerUnit xd=1.9 "d-axis synchronous reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit xq=1.7 "q-axis synchronous reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.PerUnit x1q=0.5 "q-axis transient reactance"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.Time T1d0=8 "d-axis open circuit transient time constant"
    annotation (Dialog(group="Machine parameters"));
  parameter Types.Time T1q0=0.8 "q-axis open circuit transient time constant"
    annotation (Dialog(group="Machine parameters"));
  Types.PerUnit e1q(start=e1q0) "q-axis transient voltage";
  Types.PerUnit e1d(start=e1d0) "d-axis transient voltage";
protected
  parameter Types.PerUnit vf00=V_MBtoSB*(e1q0 + (xd - x1d)*id0) "Initial value (system base)";
  parameter Types.PerUnit e1q0=vq0 + ra*iq0 + x1d*id0 "Initialization";
  parameter Types.PerUnit e1d0=vd0 + ra*id0 - x1q*iq0 "Initialization";
initial equation
  der(e1q) = 0;
  der(e1d) = 0;
equation
  der(e1q) = ((-e1q) - (xd - x1d)*id + vf_MB)/T1d0;
  if abs(xq - x1q) > Modelica.Constants.small then
    // e1d is a genuine state only when xq differs from x1q (see PSAT manual).
    der(e1d) = ((-e1d) + (xq - x1q)*iq)/T1q0 "differential equations *";
  else
    der(e1d) = (-e1d)/T1q0 "differential equations *";
  end if;
  e1q = vq + ra*iq + x1d*id;
  e1d = vd + ra*id - x1q*iq "relation between voltages and currents *";
  vf0 = vf00;
  annotation (Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={Text(
          origin={0,60},
          extent={{-60,-20},{60,20}},
          textColor={28,108,200},
          textString="Order IV")}), Documentation(info="<html>
<h4>Verification</h4>
<p>Verified against PSAT 2.1.11 (the teal frame of <a href=\"modelica://OpenIPSL.Icons.VerifiedModelPSAT\">VerifiedModelPSAT</a>; see <a href=\"modelica://OpenIPSL.UsersGuide.Testing\">UsersGuide.Testing</a>): in the PSAT unit tests on the single-machine network of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, with constant field voltage and mechanical power: a fault and a line opened and closed again, and small and large steps of the mechanical power and of the field voltage, in Dymola, OpenModelica and System Modeler. Library tests: <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order4test2\">Order4test2</a>, <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order4test2_AVR\">Order4test2_AVR</a>, <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order4test2_TG\">Order4test2_TG</a>. Not modelled, and so not compared: the magnetic saturation of the machine, the feedback gains <code>K_omega</code> and <code>K_P</code> of PSAT, and the centre of inertia. The equations for <code>D = 0</code> and for <code>xq = x1q</code> are run in no unit test, but both in the PSAT 2.1.11 example <code>d_009</code>, which matches PSAT in the three tools.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td>PSAT Manual</td>
</tr>
<tr>
<td><p>Last update</p></td>
<td>2026-12-28</td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-28: the start of <code>e1d</code> is steady state as well. Without the equation each tool chose the missing initial condition itself.</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Le Qi, KTH Royal Institute of Technology</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end Order4;
