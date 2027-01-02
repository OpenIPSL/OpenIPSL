within OpenIPSL.Electrical.Controls.PSAT.AVR;
model AVRTypeII "PSAT AVR Type 2"
  extends OpenIPSL.Icons.VerifiedModelPSAT;

  Modelica.Blocks.Interfaces.RealInput v "Generator terminal voltage [pu]"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealOutput vf "Field voltage [pu]" annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={110,0}), iconTransformation(extent={{100,-20},{140,20}})));
  Modelica.Blocks.Interfaces.RealInput vref
    "Reference generator terminal voltage [pu]" annotation (Placement(
        transformation(extent={{-140,40},{-100,80}}), iconTransformation(extent=
           {{-140,40},{-100,80}})));
  parameter Types.PerUnit vrmin=-5 "Minimum regulator voltage";
  parameter Types.PerUnit vrmax=5 "Maximum regulator voltage";
  parameter Boolean useWindupGuard=true
    "true (default, reproduces PSAT): LagLimWindupGuard, PSAT's non-windup limit; false: SimpleLagLim, as before this option (same output, its state winds up past the limit)"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(group="Limiter"));
  parameter Real Ka=100 "Amplifier gain [pu/pu]";
  parameter Types.Time Ta=0.5 "Amplifier time constant";
  parameter Real Kf=0.15 "Stabilizer gain [pu/pu]";
  parameter Types.Time Tf=0.1 "Stabilizer time constant";
  parameter Real Ke=0 "Field circuit integral deviation [pu/pu]";
  parameter Types.Time Te=0.2 "Field circuit time constant";
  parameter Types.Time Tr=0.001 "Measurement time constant";
  parameter Real Ae=0.0006 "1st ceiling coefficient";
  parameter Real Be=0.9 "2nd ceiling coefficient";
  parameter Types.PerUnit v0=1 "Initial measured voltage";
protected
  parameter Types.PerUnit vfstate=vr10 - (Ae*Modelica.Math.exp(Be*
      abs(vf00))*vf00);
  parameter Types.PerUnit vf00(fixed=false) "Initialization of vf";
  parameter Types.PerUnit vr10=Ke*vf00 + Ae*Modelica.Math.exp(Be*abs(
      vf00))*vf00 "Initialization";
  parameter Types.PerUnit vr20=-vf00*Kf/Tf "Initialization";
public
  Modelica.Blocks.Interfaces.RealOutput vref0 "Voltage reference at t=0 [pu]"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,110}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,120})));
  Modelica.Blocks.Interfaces.RealInput vf0
    "Reference generator terminal voltage [pu]" annotation (Placement(
        transformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-112}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=90,
        origin={0,-120})));
  Modelica.Blocks.Math.Feedback feedback
    annotation (Placement(transformation(extent={{30,10},{50,-10}})));
  Modelica.Blocks.Continuous.TransferFunction ExcitationSystem(
    y_start=vf00,
    a={Te,Ke},
    x_start={vfstate},
    initType=Modelica.Blocks.Types.Init.InitialOutput)
    annotation (Placement(transformation(extent={{52,-10},{72,10}})));
  NonElectrical.Nonlinear.CeilingBlock ceilingBlock(Ae=Ae, Be=Be)
    annotation (Placement(transformation(extent={{72,30},{52,50}})));
  Modelica.Blocks.Continuous.Derivative derivativeBlock(
    y_start=0,
    initType=Modelica.Blocks.Types.Init.SteadyState,
    T=Tf,
    x_start=vf00,
    k=Kf) annotation (Placement(transformation(extent={{72,-50},{52,-30}})));
  Modelica.Blocks.Math.Feedback feedback1
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  Modelica.Blocks.Continuous.FirstOrder firstOrder2(
    k=1,
    T=Tr,
    y_start=v0,
    initType=Modelica.Blocks.Types.Init.SteadyState) annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-60,-34})));
  Modelica.Blocks.Math.Feedback Verr
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  NonElectrical.Continuous.SimpleLagLim simpleLagLim(
    outMax=vrmax,
    outMin=vrmin,
    K=Ka,
    T=Ta,
    y_start=vr10) if not useWindupGuard
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  NonElectrical.Continuous.LagLimWindupGuard lagLimWindupGuard(
    outMax=vrmax,
    outMin=vrmin,
    K=Ka,
    T=Ta,
    y_start=vr10) if useWindupGuard
    annotation (Placement(transformation(extent={{-10,14},{10,34}})));
initial algorithm
  vf00 := vf0;
algorithm
  vref0 := v0 + vr10/Ka;

equation
  connect(ExcitationSystem.y, vf)
    annotation (Line(points={{73,0},{88,0},{110,0}}, color={0,0,127}));
  connect(ceilingBlock.y, feedback.u2)
    annotation (Line(points={{51,40},{40,40},{40,8}}, color={0,0,127}));
  connect(v, firstOrder2.u) annotation (Line(points={{-120,-60},{-60,-60},{-60,
          -46}}, color={0,0,127}));
  connect(Verr.u2, firstOrder2.y)
    annotation (Line(points={{-60,-8},{-60,-23}}, color={0,0,127}));
  connect(Verr.y, feedback1.u1)
    annotation (Line(points={{-51,0},{-48,0}}, color={0,0,127}));
  connect(Verr.u1, vref) annotation (Line(points={{-68,0},{-80,0},{-80,60},{-120,
          60}}, color={0,0,127}));
  connect(feedback.y, ExcitationSystem.u)
    annotation (Line(points={{49,0},{49,0},{50,0}}, color={0,0,127}));
  connect(ceilingBlock.u, vf) annotation (Line(points={{74,40},{80,40},{80,0},{
          110,0}}, color={0,0,127}));
  connect(derivativeBlock.u, vf) annotation (Line(points={{74,-40},{86,-40},{86,
          0},{110,0}}, color={0,0,127}));
  connect(feedback1.u2, derivativeBlock.y) annotation (Line(points={{-40,-8},{-40,
          -8},{-40,-40},{51,-40}}, color={0,0,127}));
  connect(feedback1.y, simpleLagLim.u)
    annotation (Line(points={{-31,0},{-12,0}}, color={0,0,127}));
  connect(simpleLagLim.y, feedback.u1)
    annotation (Line(points={{11,0},{11,0},{32,0}}, color={0,0,127}));
  connect(feedback1.y, lagLimWindupGuard.u)
    annotation (Line(points={{-31,0},{-20,0},{-20,24},{-12,24}}, color={0,0,127}));
  connect(lagLimWindupGuard.y, feedback.u1)
    annotation (Line(points={{11,24},{20,24},{20,0},{32,0}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(
        extent={{-100,-100},{100,100}},
        preserveAspectRatio=false), graphics={Text(
          extent={{32,-28},{46,-36}},
          textColor={28,108,200},
          textString="vr2"),Text(
          extent={{-2,0},{-8,12}},
          textColor={28,108,200},
          textString="vr1"),Text(
          extent={{-72,-14},{-64,-20}},
          textColor={28,108,200},
          textString="Vm"),Text(
          extent={{24,12},{30,2}},
          textColor={28,108,200},
          textString="vr")}),
    Icon(coordinateSystem(
        extent={{-100,-100},{100,100}},
        preserveAspectRatio=false), graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),Text(
          extent={{-90,80},{-50,40}},
          textColor={0,0,255},
          textString="vref"),Text(
          extent={{-100,-40},{-60,-70}},
          textColor={0,0,255},
          textString="v"),Text(
          extent={{60,20},{100,-20}},
          textColor={0,0,255},
          textString="vf"),Text(
          extent={{-40,40},{40,-40}},
          textColor={0,0,255},
          textString="AVR2"),Text(
          extent={{16,-60},{56,-100}},
          textColor={0,0,255},
          textString="vf0
"),Text( extent={{2,102},{42,62}},
          textColor={0,0,255},
          textString="vref0")}),
    Documentation(revisions="<html>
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
</html>", info="<html>
<h5 style=\"color: #ff0000\">WARNING</h5>
<p style=\"color: #ff0000\">The PSAT Toolbox called this model &quot;AVR Type II&quot;
 (see <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Milano2013], section 18.3.2</a>)
 when it actually is the &quot;IEEE <strong>Type I</strong>&quot;
 (see <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Milano2010], chapter 16.2.1</a>).</p>
<h5>Limiter of the regulator</h5>
<p>The default, <code>useWindupGuard = true</code>, reproduces PSAT: the regulator is a lag with a non-windup limit,
<a href=\"modelica://OpenIPSL.NonElectrical.Continuous.LagLimWindupGuard\">LagLimWindupGuard</a>, as in PSAT 2.1.11
(<code>@AVclass/fcall.m</code>): while the regulator is at a limit and its input pushes it further out, its state does
not move. With <code>useWindupGuard = false</code> the model uses
<a href=\"modelica://OpenIPSL.NonElectrical.Continuous.SimpleLagLim\">SimpleLagLim</a>, as before this option existed.
Its output is the same, but its state runs past the limit until the input turns back, and it needs more events.
<a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.AVR.AVRTypeII_LagLimWindupGuard\">AVRTypeII_LagLimWindupGuard</a> and
<a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.AVR.AVRTypeII_SimpleLagLim\">AVRTypeII_SimpleLagLim</a> show the
difference.</p>
<h4>Verification</h4>
<p>Verified against PSAT 2.1.11 (the teal frame of <a href=\"modelica://OpenIPSL.Icons.VerifiedModelPSAT\">VerifiedModelPSAT</a>; see <a href=\"modelica://OpenIPSL.UsersGuide.Testing\">UsersGuide.Testing</a>): in the PSAT unit tests on the single-machine network of <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIBPSAT\">SMIBPSAT</a>, with a fourth-order machine: a fault and a line opened and closed again, and small and large steps of the voltage reference, and in five of the six tests of the PSAT stabilizers, in Dymola, OpenModelica and System Modeler. Library tests: <a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.AVR.AVRTypeII_Test\">AVRTypeII_Test</a>, <a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.AVR.AVRTypeII_LagLimWindupGuard\">AVRTypeII_LagLimWindupGuard</a>. The unit tests use the default <code>useWindupGuard = true</code> and <code>Ke = 1</code>. At the default <code>Ke = 0</code>, which <code>AVRTypeII_Test</code> uses, the model and PSAT differ: PSAT then uses <code>Ke = 1</code> with a warning, while the model keeps 0, so that its exciter integrates. No test uses <code>Ta = 0</code>, where they also differ: PSAT then uses 0.1 s with a warning, while the model has no lag.</p>
</html>"));
end AVRTypeII;
