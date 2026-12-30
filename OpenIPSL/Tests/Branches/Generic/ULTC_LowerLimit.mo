within OpenIPSL.Tests.Branches.Generic;
model ULTC_LowerLimit "The generic ULTC with a voltage that stays too high: the tap goes down to m_min and stops there"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData annotation (
    Placement(transformation(origin={-60,50}, extent={{-30,-10},{30,10}})));
  OpenIPSL.Electrical.Buses.InfiniteBus slack(v_0=1.1, angle_0=0) annotation (
    Placement(transformation(extent={{-90,-10},{-70,10}})));
  OpenIPSL.Electrical.Buses.Bus B1(v_0=1.1, angle_0=0) annotation (
    Placement(transformation(extent={{-50,-10},{-30,10}})));
  OpenIPSL.Electrical.Branches.Generic.ULTC ultc(
    m0=1.0375,
    Ttap=5,
    m_max=1.1,
    m_min=1.0) annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  OpenIPSL.Electrical.Buses.Bus B2(v_0=1.14, angle_0=0) annotation (
    Placement(transformation(extent={{30,-10},{50,10}})));
  OpenIPSL.Electrical.Loads.PSSE.Load load(
    P_0=10000000,
    Q_0=1000000,
    v_0=1.14,
    angle_0=0) annotation (Placement(transformation(extent={{60,-30},{80,-10}})));
equation
  connect(slack.p, B1.p) annotation (Line(points={{-70,0},{-40,0}}, color={0,0,255}));
  connect(B1.p, ultc.p) annotation (Line(points={{-40,0},{-11,0}}, color={0,0,255}));
  connect(ultc.n, B2.p) annotation (Line(points={{11,0},{40,0}}, color={0,0,255}));
  connect(B2.p, load.p) annotation (Line(points={{40,0},{70,0},{70,-10}}, color={0,0,255}));
  annotation (experiment(StopTime = 60, Interval = 0.01, Tolerance = 0.0001),
    Documentation(info="<html>
<p>
The secondary voltage <code>B2.v</code> stays above <code>vhigh = 1.06</code> at every tap position, so the tap
ratio <code>ultc.m</code> moves down from <code>m0 = 1.0375</code> in single steps of 0.0125, one every
<code>Ttap = 5</code> s, and stops at <code>m_min = 1.0</code>, three steps below its start. The test
<a href=\"modelica://OpenIPSL.Tests.Branches.Generic.ULTC\">ULTC</a> reaches only the upper limit.
</p>
<p>
It was added with OpenIPSL pull request #529: before the lower-limit guard of
<a href=\"modelica://OpenIPSL.Electrical.Branches.Generic.ULTC\">ULTC</a> was corrected there, the tap went one step
below <code>m_min</code>, to 0.9875.
</p>
<p>What to plot: <code>ultc.m</code> and <code>B2.v</code>.</p>
</html>"));
end ULTC_LowerLimit;
