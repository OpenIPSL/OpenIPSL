within OpenIPSL.Tests.NonElectrical.Logical;
model NegCurLogic "Test the block NegCurLogic with negative field current"
  extends Modelica.Icons.Example;
  OpenIPSL.NonElectrical.Logical.NegCurLogic noCrowbar(RC_rfd=0, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,60},{30,90}})));
  OpenIPSL.NonElectrical.Logical.NegCurLogic nearZeroRatio(RC_rfd=1e-18, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,15},{30,45}})));
  OpenIPSL.NonElectrical.Logical.NegCurLogic crowbar(RC_rfd=10, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,-30},{30,0}})));
  OpenIPSL.NonElectrical.Logical.NegCurLogic highRegulatorVoltage(RC_rfd=10, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,-75},{30,-45}})));
  Modelica.Blocks.Sources.RealExpression regulatorVoltage(y=-10)
    annotation (Placement(transformation(extent={{-80,74},{-60,94}})));
  Modelica.Blocks.Sources.RealExpression fieldCurrent(y=-1)
    annotation (Placement(transformation(extent={{-80,-79},{-60,-59}})));
  Modelica.Blocks.Sources.RealExpression regulatorVoltageHigh(y=15)
    annotation (Placement(transformation(extent={{-80,-61},{-60,-41}})));
equation
  connect(regulatorVoltage.y, noCrowbar.Vd)
    annotation (Line(points={{-59,84},{-3,84}}, color={0,0,127}));
  connect(regulatorVoltage.y, nearZeroRatio.Vd)
    annotation (Line(points={{-59,84},{-40,84},{-40,39},{-3,39}}, color={0,0,127}));
  connect(regulatorVoltage.y, crowbar.Vd)
    annotation (Line(points={{-59,84},{-40,84},{-40,-6},{-3,-6}}, color={0,0,127}));
  connect(regulatorVoltageHigh.y, highRegulatorVoltage.Vd)
    annotation (Line(points={{-59,-51},{-3,-51}}, color={0,0,127}));
  connect(fieldCurrent.y, highRegulatorVoltage.XadIfd)
    annotation (Line(points={{-59,-69},{-3,-69}}, color={0,0,127}));
  connect(fieldCurrent.y, crowbar.XadIfd)
    annotation (Line(points={{-59,-69},{-20,-69},{-20,-24},{-3,-24}}, color={0,0,127}));
  connect(fieldCurrent.y, nearZeroRatio.XadIfd)
    annotation (Line(points={{-59,-69},{-20,-69},{-20,21},{-3,21}}, color={0,0,127}));
  connect(fieldCurrent.y, noCrowbar.XadIfd)
    annotation (Line(points={{-59,-69},{-20,-69},{-20,66},{-3,66}}, color={0,0,127}));
  assert(abs(noCrowbar.Efd + 10) < 1e-6, "Without a crowbar, Efd is not the regulator voltage");
  assert(abs(nearZeroRatio.Efd - 1e-18) < 1e-24, "With a crowbar ratio near zero, Efd is not the crowbar voltage");
  assert(abs(crowbar.Efd - 10) < 1e-6, "With a crowbar, Efd is not the crowbar voltage");
  assert(abs(highRegulatorVoltage.Efd - 15) < 1e-6, "With a crowbar and a higher regulator voltage, Efd is not the regulator voltage");
  annotation (
    experiment(StopTime=1),
    Documentation(info="<html>
<p>
The field current is -1 pu, and the inputs are constant. The model stops with an error when the field voltage of one of
the four blocks is wrong:
</p>
<ul>
<li><code>RC_rfd = 0</code>, regulator voltage -10 pu: the regulator voltage, -10 pu.</li>
<li><code>RC_rfd = 1e-18</code>, regulator voltage -10 pu: the crowbar voltage, 1e-18 pu. PSS/E 36.2.1 uses the crowbar for every ratio above zero,
however small.</li>
<li><code>RC_rfd = 10</code>, regulator voltage -10 pu: the crowbar voltage, 10 pu.</li>
<li><code>RC_rfd = 10</code>, regulator voltage 15 pu: the regulator voltage, 15 pu, because it is the higher one.</li>
</ul>
</html>"));
end NegCurLogic;
