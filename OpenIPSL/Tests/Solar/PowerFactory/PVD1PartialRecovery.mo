within OpenIPSL.Tests.Solar.PowerFactory;
model PVD1PartialRecovery "PVD1 after a short dip of the frequency, with half of the tripped generation reconnected"
  extends Modelica.Icons.Example;
  Modelica.Blocks.Sources.Pulse frequency(
    amplitude=-0.0095,
    width=3,
    period=10,
    nperiod=1,
    offset=1,
    startTime=1) annotation (Placement(transformation(
        origin={70,30},
        extent={{10,-10},{-10,10}})));
  Modelica.Blocks.Sources.Step voltage(
    height=-0.05,
    offset=1,
    startTime=0.5) annotation (Placement(transformation(
        origin={70,-20},
        extent={{10,-10},{-10,10}})));
  Electrical.Solar.PowerFactory.General.ElmVac elmVac(angle_0=0, v_0=1) annotation (Placement(transformation(
        origin={30,0},
        extent={{10,-10},{-10,10}})));
  Electrical.Solar.PowerFactory.WECC.PVD1.PlantPVD1 plantPVD1(
    M_b(displayUnit="V.A") = 0.5e6,
    fr_recov=0.5,
    P_0=300000,
    Q_0=100000) annotation (Placement(transformation(
        origin={-30,0},
        extent={{-10,-10},{10,10}})));
  inner Electrical.SystemBase SysData annotation (Placement(transformation(
        origin={-70.5,90},
        extent={{-29.5,-10},{29.5,10}})));
equation
  connect(voltage.y, elmVac.v) annotation (Line(points={{59,-20},{50,-20},{50,-6},{40.4,-6},{40.4,-4}}, color={0,0,127}));
  connect(frequency.y, elmVac.f0) annotation (Line(points={{59,30},{50,30},{50,6},{40.4,6},{40.4,4}}, color={0,0,127}));
  connect(plantPVD1.p, elmVac.p) annotation (Line(points={{-19,0},{18,0},{18,0},{19,0}}, color={0,0,255}));
  annotation (experiment(
      StartTime=0,
      StopTime=2,
      Tolerance=1e-6,
      Interval=0.001), Documentation(info="<html>
<p>
Simulate for 2 seconds.
</p>
<p>
At 1 s the frequency dips to 0.9905 pu for 0.3 s, almost to <code>Ft0 = 0.99</code>, and about 88 % of the generation trips. With
<code>fr_recov = 0.5</code> half of it reconnects when the frequency returns: the active current ends at 0.354 pu, against 0.632 pu
before the dip.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>plantPVD1.pvd1.frequency_tripping.TrpLow</code></li>
<li><code>plantPVD1.pvd1.Ip</code></li>
<li><code>plantPVD1.pvd1.Iq</code></li>
</ul>
</html>"));
end PVD1PartialRecovery;
