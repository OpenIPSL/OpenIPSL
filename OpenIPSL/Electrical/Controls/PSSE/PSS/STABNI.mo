within OpenIPSL.Electrical.Controls.PSSE.PSS;
model STABNI "STABNI - Power Sensitive Stabilizer Model Type NI (NVE) [PSSE-MODELS]"
  parameter Types.PerUnit K=1 "Stabilizer gain. It must be equal to or greater than 0";
  parameter Types.Time T_1=1 "Lead time constant of the lead-lag. It must be greater than 0";
  parameter Types.Time T_2=1 "Time constant of the input low-pass filter, not used: PSS/E 36.2.1 does not apply it either (see the Documentation). It must be equal to or greater than 0";
  parameter Types.Time T_0=1 "Time constant of the two washouts, of the lag of the lead-lag and of the output lag. It must be greater than 0";
  parameter Types.PerUnit LIMIT=5 "Limit of the stabilizer output (+/-), on the state of the output lag, without windup. It must be equal to or greater than 0";
  Modelica.Blocks.Interfaces.RealInput PELEC "Machine electrical power (machine base)" annotation (Placement(
        transformation(extent={{-160,-20},{-120,20}}), iconTransformation(
          extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealOutput VOTHSG "Stabilizer output signal" annotation (Placement(
        transformation(extent={{120,-10},{140,10}}), iconTransformation(extent={{100,-10},{120,10}})));
protected
  Modelica.Blocks.Math.Gain imGain(k=K)
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  NonElectrical.Continuous.LeadLag imLeadLag(
    K=1,
    T1=T_1,
    T2=T_0,
    y_start=0)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Continuous.Derivative imDerivativeLag(
    T=T_0,
    k=T_0,
    y_start=0,
    initType=Modelica.Blocks.Types.Init.InitialOutput)
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  Modelica.Blocks.Continuous.Derivative imDerivativeLag1(
    T=T_0,
    k=T_0,
    y_start=0,
    initType=Modelica.Blocks.Types.Init.InitialOutput)
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  NonElectrical.Continuous.LagLimWindupGuard imSimpleLag1(
    K=1,
    T=T_0,
    y_start=0,
    outMax=LIMIT,
    outMin=-LIMIT) annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Modelica.Blocks.Math.Gain gain(k=-1)
    annotation (Placement(transformation(extent={{96,-10},{116,10}})));
equation
  assert(LIMIT >= 0, "STABNI: LIMIT must not be negative (0 for no stabilizer output)");
  connect(VOTHSG, gain.y)
    annotation (Line(points={{130,0},{124,0},{117,0}}, color={0,0,127}));
  connect(PELEC, imGain.u)
    annotation (Line(points={{-140,0},{-102,0}}, color={0,0,127}));
  connect(imGain.y, imDerivativeLag.u)
    annotation (Line(points={{-79,0},{-72,0}}, color={0,0,127}));
  connect(imDerivativeLag.y, imDerivativeLag1.u)
    annotation (Line(points={{-49,0},{-45.5,0},{-42,0}}, color={0,0,127}));
  connect(imDerivativeLag1.y, imLeadLag.u)
    annotation (Line(points={{-19,0},{-15.5,0},{-12,0}}, color={0,0,127}));
  connect(imLeadLag.y, imSimpleLag1.u)
    annotation (Line(points={{11,0},{14.5,0},{18,0}}, color={0,0,127}));
  connect(imSimpleLag1.y, gain.u)
    annotation (Line(points={{41,0},{94,0}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(extent={{-120,-40},{120,
            40}})),
    Icon(graphics={Rectangle(extent={{-100,100},{100,-100}},
                                                           lineColor=
           {28,108,200}),Text(
          extent={{-40,80},{40,40}},
          textColor={28,108,200},
          textString="STABNI"),Text(
          extent={{-92,20},{-50,-20}},
          textColor={28,108,200},
          textString="PELEC"),Text(
          extent={{48,20},{90,-20}},
          textColor={28,108,200},
          textString="VOTHSG")}),
    Documentation(info="<html>
<p>Power sensitive stabilizer of type NI (NVE). The machine electrical power <code>PELEC</code>, on the machine base,
passes through the gain <code>K</code>, two washouts <code>s T_0/(1 + s T_0)</code>, the lead-lag
<code>(1 + s T_1)/(1 + s T_0)</code> and the output lag <code>1/(1 + s T_0)</code>, which is limited to
<code>&plusmn;LIMIT</code> without windup; the output <code>VOTHSG</code> is its negative. This is the block diagram
of the PSS/E Model Library (section STABNI) as PSS/E 36.2.1 computes it, with two differences from the diagram
that runs of PSS/E 36.2.1 show:</p>
<ul>
<li>The input low-pass filter <code>K/(1 + s T_2)</code> of the diagram is not in the signal path: PSS/E 36.2.1
computes its state but feeds <code>K PELEC</code> to the rest of the chain: its output <code>VOTHSG</code> is
the same to the last digit for <code>T_2 = 0.05</code> s and 0.2 s. The model feeds <code>K PELEC</code> as well;
<code>T_2</code> is kept as a parameter for the data's sake and is not used.</li>
<li>The limit acts on the state of the output lag (the fifth state, \"Output\"), without windup: the state stops
at the limit, and leaves it when the lag's input crosses back inside the limit
(<a href=\"modelica://OpenIPSL.NonElectrical.Continuous.LagLimWindupGuard\">LagLimWindupGuard</a>).</li>
</ul>
<p>Compared with PSS/E 36.2.1 in
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.STABNI\">Tests.Controls.PSSE.PSS.STABNI</a> and
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.STABNIMachineBase\">Tests.Controls.PSSE.PSS.STABNIMachineBase</a>:
with the data of these two tests, with the fault applied and cleared at the same instants in both, and at a
solver tolerance of 1e-8, <code>VOTHSG</code> differs from PSS/E's by less than 1e-5 pu (rms over 10 s). PSS/E's own runs at time steps of
0.25 ms and 0.125 ms differ from each other by 6e-6 and 1.6e-5 pu. With faster data (a large <code>K</code>, a small <code>T_0</code>) the difference grows at the instants when
the output leaves or reaches its limit, and there it depends on PSS/E's time step.</p>
</html>",
      revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Manual</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-28</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-28: as PSS/E 36.2.1, the input low-pass filter with <code>T_2</code> is out of the signal path, and the
output lag is limited without windup; before, the input was filtered and the lag's output was clipped after it.
Compared with PSS/E 36.2.1.</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/tinrabuzin\">@tinrabuzin</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end STABNI;
