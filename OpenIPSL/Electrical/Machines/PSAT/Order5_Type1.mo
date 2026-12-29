within OpenIPSL.Electrical.Machines.PSAT;
model Order5_Type1 "5th order machine model, type 1"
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
  parameter Types.Time T2q0=0.02
    "q-axis open circuit sub-transient time constant"
    annotation (Dialog(group="Machine parameters"));
  Types.PerUnit e1q(start=e1q0) "q-axis transient voltage";
  Types.PerUnit e1d(start=e1d0) "d-axis transient voltage";
  Types.PerUnit e2d(start=e2d0) "d-axis sub-transient voltage";
protected
  parameter Types.PerUnit vf00=V_MBtoSB*(e1q0 + (xd - x1d)*id0) "Init. val. [pu, SB]";
  parameter Types.PerUnit e1q0=vq0 + ra*iq0 + x1d*id0 "Initialization";
  parameter Types.PerUnit e1d0=(xq - x1q - T2q0/T1q0*x1d/x1q*(xq - x1q))*iq0 "Initialization";
  parameter Types.PerUnit e2d0=vd0 + ra*id0 - x1d*iq0 "Initialization";
initial equation
  der(e1q) = 0;
  der(e1d) = 0;
  der(e2d) = 0;
equation
  der(e1q) = ((-e1q) - (xd - x1d)*id + vf_MB)/T1d0;
  der(e1d) = ((-e1d) + (xq - x1q - T2q0/T1q0*x1d/x1q*(xq - x1q))*iq)/T1q0
    "differential equations/";
  der(e2d) = ((-e2d) + e1d + (x1q - x1d + T2q0/T1q0*x1d/x1q*(xq - x1q))*iq)/
    T2q0 "differential equations/";
  e1q = vq + ra*iq + x1d*id;
  e2d = vd + ra*id - x1d*iq "relation between voltages and currents/";
  vf0 = vf00;
  annotation (Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={Text(
          origin={0,60},
          extent={{-60,-20},{60,20}},
          fontName="Arial",
          textColor={28,108,200},
          textString="Order V - Type 1")}), Documentation(info="<html>
<h4>Verification</h4>
<p>Verified against PSAT 2.1.11 (the teal frame of <a href=\"modelica://OpenIPSL.Icons.VerifiedModelPSAT\">VerifiedModelPSAT</a>; see <a href=\"modelica://OpenIPSL.UsersGuide.Testing\">UsersGuide.Testing</a>): in the PSAT unit tests on the single-machine network of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, with constant field voltage and mechanical power: a fault and a line opened and closed again, and small and large steps of the mechanical power and of the field voltage, in Dymola, OpenModelica and System Modeler. Library test: <a href=\"modelica://OpenIPSL.Tests.Machines.PSAT.Order5test2\">Order5test2</a>. Not modelled, and so not compared: the magnetic saturation of the machine, the feedback gains <code>K_omega</code> and <code>K_P</code> of PSAT, and the centre of inertia. The equation for <code>D = 0</code>, a branch of its own, is not compared with PSAT: no unit test uses it, while some library tests do, the one named here among them.</p>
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
<td><p>Author</p></td>
<td><p>Le Qi, KTH Royal Institute of Technology</p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end Order5_Type1;
