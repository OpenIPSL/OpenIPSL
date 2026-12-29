within OpenIPSL.Electrical.Renewables.PSSE.WindDriveTrain;
model WTDTA1 "Generic Drive Train Model for Type 3 and Type 4 Wind Machines"
  extends OpenIPSL.Icons.VerifiedModel120;
  extends
    OpenIPSL.Electrical.Renewables.PSSE.WindDriveTrain.BaseClasses.BaseWTDT;

  import Modelica.Constants.pi;

  parameter Modelica.Units.SI.Time H = 5.3 "Total inertia constant (No predefined range)";
  parameter OpenIPSL.Types.PerUnit DAMP = 0 "Machine damping factor (No predefined range)";
  parameter Real Htfrac = 0.92 "Turbine inertia fraction, Ht/H (No predefined range)";
  parameter Modelica.Units.SI.Frequency Freq1 = 2.132 "First shaft torsional resonancy frequency (No predefined range)";
  parameter OpenIPSL.Types.PerUnit Dshaft = 2 "Shaft damping factor (No predefined range)";

  Modelica.Blocks.Math.Gain Coef1(k=Dshaft) annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-70,20})));
  Modelica.Blocks.Continuous.Integrator integrator(k=1/(2*Ht),
    initType=Modelica.Blocks.Types.Init.InitialState,
    y_start=W0)
    annotation (Placement(transformation(extent={{-46,50},{-26,70}})));
  Modelica.Blocks.Continuous.Integrator integrator1(k=1/(2*Hg),
    initType=Modelica.Blocks.Types.Init.InitialState,
    y_start=W0)
    annotation (Placement(transformation(extent={{-16,-70},{4,-50}})));
  Modelica.Blocks.Math.Gain Coef2(k=DAMP) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-30,-20})));
  Modelica.Blocks.Math.Add add(k2=-1)
    annotation (Placement(transformation(extent={{20,-10},{40,10}})));
  Modelica.Blocks.Sources.RealExpression realExpression(y=add.y) annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={-30,20})));
  Modelica.Blocks.Math.Gain w0__(k=w0) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={60,0})));
  Modelica.Blocks.Math.Add add2(k1=-1)
    annotation (Placement(transformation(extent={{24,-84},{44,-104}})));
  Modelica.Blocks.Sources.RealExpression realExpression1(y=integrator2.y)
                                                                 annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={-70,-4})));
  Modelica.Blocks.Continuous.Integrator integrator2(
    k=Kshaft,
    initType=Modelica.Blocks.Types.Init.InitialState,
    y_start=T0)
    annotation (Placement(transformation(extent={{80,-10},{100,10}})));
  Modelica.Blocks.Math.Gain w0_(k=w0) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={64,-94})));
  Modelica.Blocks.Continuous.Integrator integrator3(k=1, y_start=0)
    annotation (Placement(transformation(extent={{84,-104},{104,-84}})));

  Modelica.Blocks.Math.Add shaftTorque "Torque of the shaft: its twist and its damping"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={-100,10})));
  Modelica.Blocks.Math.Add turbineTorque(k2=-1)
    "Aerodynamic torque less the torque of the shaft"
    annotation (Placement(transformation(extent={{-80,50},{-60,70}})));
  Modelica.Blocks.Math.Division speedRatio
    "Generator speed divided by turbine speed" annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={90,34})));
  Modelica.Blocks.Math.Product shaftTorqueGenerator
    "Torque of the shaft on the generator, as in PSS/E"
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  Modelica.Blocks.Math.Add3 generatorTorque(k1=-1, k3=-1)
    "Torque of the shaft less the damping and the electrical torque"
    annotation (Placement(transformation(extent={{-48,-70},{-28,-50}})));
  Modelica.Blocks.Math.Add add3(k2=+1)
    annotation (Placement(transformation(extent={{20,70},{40,90}})));
  Modelica.Blocks.Sources.Constant const(k=1)
    annotation (Placement(transformation(extent={{-20,76},{0,96}})));
  Modelica.Blocks.Math.Add add4(k2=+1)
    annotation (Placement(transformation(extent={{64,-56},{84,-36}})));
  Modelica.Blocks.Sources.Constant const1(k=1)
    annotation (Placement(transformation(extent={{24,-50},{44,-30}})));
  Modelica.Blocks.Math.Division division1
    annotation (Placement(transformation(extent={{-112,-96},{-92,-76}})));
protected
  parameter OpenIPSL.Types.PerUnit Ht = H*Htfrac;
  parameter OpenIPSL.Types.PerUnit Hg = H - Ht;
  parameter OpenIPSL.Types.PerUnit Kshaft = 2*Ht*Hg*(2*pi*Freq1)^2/(H*w0);
  parameter Modelica.Units.SI.AngularVelocity w0 = 2*pi*fn;
  parameter OpenIPSL.Types.PerUnit T0(fixed=false);

initial equation

   T0 = P0;

equation
  connect(Coef1.u, realExpression.y)
    annotation (Line(points={{-58,20},{-41,20}}, color={0,0,127}));
  connect(Coef1.y, shaftTorque.u2) annotation (Line(points={{-81,20},{-84,20},{-84,
          16},{-88,16}}, color={0,0,127}));
  connect(realExpression1.y, shaftTorque.u1) annotation (Line(points={{-81,-4},{
          -84,-4},{-84,4},{-88,4}}, color={0,0,127}));
  connect(Pm, turbineTorque.u1) annotation (Line(points={{-140,60},{-90,60},{-90,
          66},{-82,66}}, color={0,0,127}));
  connect(shaftTorque.y, turbineTorque.u2) annotation (Line(points={{-111,10},{-114,
          10},{-114,54},{-82,54}}, color={0,0,127}));
  connect(turbineTorque.y, integrator.u)
    annotation (Line(points={{-59,60},{-48,60}}, color={0,0,127}));
  connect(shaftTorque.y, shaftTorqueGenerator.u2) annotation (Line(points={{-111,
          10},{-114,10},{-114,-66},{-82,-66}}, color={0,0,127}));
  connect(speedRatio.y, shaftTorqueGenerator.u1) annotation (Line(points={{79,34},
          {60,34},{60,40},{-55,40},{-55,-36},{-86,-36},{-86,-54},{-82,-54}},
        color={0,0,127}));
  connect(shaftTorqueGenerator.y, generatorTorque.u2)
    annotation (Line(points={{-59,-60},{-50,-60}}, color={0,0,127}));
  connect(Coef2.y, generatorTorque.u1) annotation (Line(points={{-41,-20},{-52,-20},
          {-52,-52},{-50,-52}}, color={0,0,127}));
  connect(division1.y, generatorTorque.u3) annotation (Line(points={{-91,-86},{-54,
          -86},{-54,-68},{-50,-68}}, color={0,0,127}));
  connect(generatorTorque.y, integrator1.u)
    annotation (Line(points={{-27,-60},{-18,-60}}, color={0,0,127}));
  connect(integrator1.y, add.u2) annotation (Line(points={{5,-60},{12,-60},{12,-6},
          {18,-6}}, color={0,0,127}));
  connect(Coef2.u, add.u2) annotation (Line(points={{-18,-20},{12,-20},{12,-6},{
          18,-6}}, color={0,0,127}));
  connect(add.y, w0__.u)
    annotation (Line(points={{41,0},{48,0}}, color={0,0,127}));
  connect(w0__.y, integrator2.u)
    annotation (Line(points={{71,0},{78,0}}, color={0,0,127}));
  connect(add2.u2, add.u2) annotation (Line(points={{22,-88},{12,-88},{12,-6},{18,
          -6}}, color={0,0,127}));
  connect(add2.y, w0_.u)
    annotation (Line(points={{45,-94},{52,-94}}, color={0,0,127}));
  connect(w0_.y, integrator3.u)
    annotation (Line(points={{75,-94},{82,-94}}, color={0,0,127}));
  connect(integrator.y, wt)
    annotation (Line(points={{-25,60},{130,60}}, color={0,0,127}));
  connect(add.u1, wt) annotation (Line(points={{18,6},{12,6},{12,60},{130,60}},
        color={0,0,127}));
  connect(add3.u2, wt) annotation (Line(points={{18,74},{12,74},{12,60},{130,60}},
        color={0,0,127}));
  connect(const.y, add3.u1)
    annotation (Line(points={{1,86},{18,86}}, color={0,0,127}));
  connect(const1.y, add4.u1)
    annotation (Line(points={{45,-40},{62,-40}}, color={0,0,127}));
  connect(add4.u2, add.u2) annotation (Line(points={{62,-52},{50,-52},{50,-60},{
          12,-60},{12,-6},{18,-6}}, color={0,0,127}));
  connect(add4.y, speedRatio.u1) annotation (Line(points={{85,-46},{110,-46},{110,
          28},{102,28}}, color={0,0,127}));
  connect(add3.y, speedRatio.u2) annotation (Line(points={{41,80},{110,80},{110,
          40},{102,40}}, color={0,0,127}));
  connect(Pe, division1.u1) annotation (Line(points={{-140,-60},{-118,-60},{-118,
          -80},{-114,-80}}, color={0,0,127}));
  connect(division1.u2, add4.y) annotation (Line(points={{-114,-92},{-118,-92},{
          -118,-116},{110,-116},{110,-46},{85,-46}}, color={0,0,127}));
  connect(wg, add4.y) annotation (Line(points={{130,-60},{110,-60},{110,-46},
          {85,-46}}, color={0,0,127}));
  connect(add2.u1, W_0) annotation (Line(points={{22,-100},{-60,-100},{-60,-140}},
        color={0,0,127}));
  annotation (Diagram(coordinateSystem(extent={{-120,-120},{120,120}})), Icon(
        coordinateSystem(extent={{-120,-120},{120,120}})),
    Documentation(info="<html>
<p>
The WTDTA1 component is a simplified model for the purpose of emulating the behavior of torsional mode oscillations.
The wind turbine shaft damping coefficient (Dshaft) in the drive-train model represents the net damping of the torsional mode seen in the post
fault electrical power response. In real equipment, the drive train oscillation are damped through active control signals, much different from the
simple two mass drive train model represents in the WTDTA1 component. Thus, the drive-train is not a real physical representation of the real drive-train.
</p>
<h4>Equations</h4>
<p>
With <code>dwt</code> and <code>dwg</code> the speed deviations of the turbine and of the generator, <code>Ht = H*Htfrac</code>,
<code>Hg = H - Ht</code> and <code>w0</code> the synchronous speed, the torque of the shaft is
<code>Ts = K*twist + Dshaft*(dwt - dwg)</code> with <code>K = 2*Ht*Hg*(2*pi*Freq1)^2/(H*w0)</code>, and
</p>
<blockquote>
<p><code>der(twist) = w0*(dwt - dwg)</code></p>
<p><code>2*Ht*der(dwt) = Pm - Ts</code></p>
<p><code>2*Hg*der(dwg) = Ts*(1 + dwg)/(1 + dwt) - Pe/(1 + dwg) - DAMP*dwg</code></p>
</blockquote>
<p>
The output <code>wg</code> is the generator speed <code>1 + dwg</code>, the output <code>wt</code> the speed deviation <code>dwt</code> of the turbine.
</p>
<p>
Two terms follow PSS&reg;E and not the usual model of two masses. The shaft acts on the generator with the torque <code>Ts*(1 + dwg)/(1 + dwt)</code>
and on the turbine with <code>Ts</code>; in the usual model both are <code>Ts</code>. And the input <code>Pm</code> is used as the
aerodynamic torque, not divided by the speed. In <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.Wind\">Wind</a> it is the initial
power, so the torque stays constant. PSS&reg;E does so when no aerodynamic model is attached to the drive train, and this library has none.
In the test WTDTA1ShaftOscillation (<code>Dshaft = 1</code>, 0.4 pu) the shaft oscillation has a damping of 2.4 % with these terms, as in
PSS&reg;E, and of 4.2 % without them.
</p>
<p>
The first term takes damping away as the power rises, in PSS&reg;E as here. With the default <code>Dshaft = 2</code> the oscillation at
rated power (1 pu of the machine base) is still damped, lightly enough to be seen: 1.1 % with <code>TOscillation = 0</code> and 3.1 % with
<code>TOscillation = 1</code>. With <code>Dshaft = 1</code> it grows above about 0.57 pu and 0.77 pu of the machine base. These numbers hold
for the plant of the tests below after a weak fault (<code>R + jX = 0.1 + j1</code> pu, 0.15 s), with the limits <code>Pmax</code> and
<code>Imax</code> of REECA1 raised to 2 so that they do not act. With the limits of the tests (1 and 1.1), which act at rated power, the
oscillation still decays with <code>Dshaft = 2</code>. When the generator speed reaches zero the simulation stops.
</p>
<p>
The dampings given here and in the tests are those of a damped sinusoid with a quadratic trend, fitted to the generator speed from 2.6 to
5.5 s, with the fault from 2 to 2.15 s.
</p>
<h4>Comparison with PSS&reg;E</h4>
<p>
The equations were found from the states of WTDTA1 in PSS&reg;E 36.2.1, in five cases with different inertias and dampings. The tests
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1ShaftOscillation\">WTDTA1ShaftOscillation</a> and
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1Damping\">WTDTA1Damping</a> run two of them after a fault,
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1PowerReference\">WTDTA1PowerReference</a> runs a step of the
active power reference and
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1LoadChange\">WTDTA1LoadChange</a> a change of load.
The largest difference of the generator speed from PSS&reg;E is 2.4e-4 pu, after the fault.
</p>
<p>The modelling of such devices is based, mainly, on the following references:</p>
<ul>
<li>Siemens: \"PSS&reg;E Model Library\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-MODELS]</a>,</li>
<li>WECC: \"Wind Power Plant Dynamic Modeling Guideline\"
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[WECCWind]</a>.</li>
</ul>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E 36.2.1</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-28</p></td>
</tr>
<tr>
<td><p>Revisions</p></td>
<td><p>2026-12-28: the torque of the shaft on the generator and the constant aerodynamic torque as in PSS&reg;E, the default
<code>Dshaft</code> 2 instead of 1, four tests against PSS&reg;E and the verified mark</p></td>
</tr>
</table>
</html>"));
end WTDTA1;
