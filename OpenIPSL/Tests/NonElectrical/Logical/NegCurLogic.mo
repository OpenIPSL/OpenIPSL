within OpenIPSL.Tests.NonElectrical.Logical;
model NegCurLogic "Test the block NegCurLogic with negative field current: no crowbar, a ratio near zero and the usual ratio"
  extends Modelica.Icons.Example;
  OpenIPSL.NonElectrical.Logical.NegCurLogic noCrowbar(RC_rfd=0, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,40},{40,80}})));
  OpenIPSL.NonElectrical.Logical.NegCurLogic nearZeroRatio(RC_rfd=1e-18, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,-20},{40,20}})));
  OpenIPSL.NonElectrical.Logical.NegCurLogic crowbar(RC_rfd=10, nstartvalue=0)
    annotation (Placement(transformation(extent={{0,-80},{40,-40}})));
  Modelica.Blocks.Sources.RealExpression regulatorVoltage(y=-10)
    annotation (Placement(transformation(extent={{-80,62},{-60,82}})));
  Modelica.Blocks.Sources.RealExpression fieldCurrent(y=-1)
    annotation (Placement(transformation(extent={{-80,-82},{-60,-62}})));
equation
  connect(regulatorVoltage.y, noCrowbar.Vd)
    annotation (Line(points={{-59,72},{-4,72}}, color={0,0,127}));
  connect(regulatorVoltage.y, nearZeroRatio.Vd)
    annotation (Line(points={{-59,72},{-40,72},{-40,12},{-4,12}}, color={0,0,127}));
  connect(regulatorVoltage.y, crowbar.Vd)
    annotation (Line(points={{-59,72},{-40,72},{-40,-48},{-4,-48}}, color={0,0,127}));
  connect(fieldCurrent.y, crowbar.XadIfd)
    annotation (Line(points={{-59,-72},{-4,-72}}, color={0,0,127}));
  connect(fieldCurrent.y, nearZeroRatio.XadIfd)
    annotation (Line(points={{-59,-72},{-20,-72},{-20,-12},{-4,-12}}, color={0,0,127}));
  connect(fieldCurrent.y, noCrowbar.XadIfd)
    annotation (Line(points={{-59,-72},{-20,-72},{-20,48},{-4,48}}, color={0,0,127}));
  assert(abs(noCrowbar.Efd + 10) < 1e-6, "Without a crowbar, Efd is not the regulator voltage");
  assert(abs(nearZeroRatio.Efd) < 1e-6, "With a crowbar ratio near zero, Efd is not the crowbar voltage");
  assert(abs(crowbar.Efd - 10) < 1e-6, "With a crowbar, Efd is not the crowbar voltage");
  annotation (
    experiment(StopTime=1),
    Documentation(info="<html>
<p>
The field current is -1 pu and the regulator voltage -10 pu, both constant. The model stops with an error when the field
voltage of one of the three blocks is wrong:
</p>
<ul>
<li><code>RC_rfd = 0</code>: the regulator voltage, -10 pu.</li>
<li><code>RC_rfd = 1e-18</code>: the crowbar voltage, 1e-18 pu. PSS/E 36.2.1 uses the crowbar for every ratio above zero,
however small.</li>
<li><code>RC_rfd = 10</code>: the crowbar voltage, 10 pu.</li>
</ul>
</html>"));
end NegCurLogic;
