within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFaultVariants "Bolted fault at the load bus: the load with a switch and the load with an input"
  extends LoadBusFault;
  OpenIPSL.Electrical.Loads.PSSE.Load_switch switchedLoad(
    t1=1,
    t2=6,
    characteristic=2,
    P_0=10000000,
    Q_0=2000000,
    v_0=constantLoad.v_0,
    angle_0=constantLoad.angle_0) annotation (Placement(transformation(extent={{-70,-72},{-50,-52}})));
  OpenIPSL.Electrical.Loads.PSSE.Load_ExtInput inputLoad(
    d_P=0,
    t1=0,
    d_t=0,
    characteristic=2,
    P_0=0,
    Q_0=0,
    v_0=constantLoad.v_0,
    angle_0=constantLoad.angle_0) annotation (Placement(transformation(extent={{-100,-72},{-80,-52}})));
  Modelica.Blocks.Sources.Step inputPower(height=0.05, startTime=1)
    annotation (Placement(transformation(extent={{-140,-66},{-120,-46}})));
equation
  connect(switchedLoad.p, LOAD.p) annotation (Line(points={{-60,-52},{-60,-40},{0,-40},{0,0}}, color={0,0,255}));
  connect(inputLoad.p, LOAD.p) annotation (Line(points={{-90,-52},{-90,-40},{0,-40},{0,0}}, color={0,0,255}));
  connect(inputPower.y, inputLoad.u) annotation (Line(points={{-119,-56},{-98.1,-56.5}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Loads.PSSE.LoadBusFault\">LoadBusFault</a> with two more loads at the faulted
bus, so that each load model is simulated at zero voltage: <code>Load_switch</code> with 10 MW and 2 Mvar from 1 s
to 6 s, and <code>Load_ExtInput</code> without a load of its own, whose input adds 5 MW of constant power from 1 s on.
Both draw nothing before 1 s, so the test starts at rest on the power flow of <code>SMIB</code>.</p>
</html>"));
end LoadBusFaultVariants;
