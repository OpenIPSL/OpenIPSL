within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFaultVariants "Bolted fault at the load bus: each of the four load models"
  extends LoadBusFault(constantLoad(
      P_0=40000000,
      Q_0=8000000,
      d_P=0.05,
      t1=1,
      d_t=5));
  OpenIPSL.Electrical.Loads.PSSE.Load plainLoad(
    characteristic=2,
    a=Complex(0.3, 0.3),
    b=Complex(0.3, 0.3),
    P_0=10000000,
    Q_0=2000000,
    v_0=constantLoad.v_0,
    angle_0=constantLoad.angle_0) annotation (Placement(transformation(extent={{-70,-110},{-50,-90}})));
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
  connect(plainLoad.p, LOAD.p) annotation (Line(points={{-60,-90},{-60,-80},{-44,-80},{-44,-40},{0,-40},{0,0}}, color={0,0,255}));
  connect(inputPower.y, inputLoad.u) annotation (Line(points={{-119,-56},{-98.1,-56.5}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Loads.PSSE.LoadBusFault\">LoadBusFault</a> with each of the four load models
at the faulted bus, so that each is simulated at zero voltage:</p>
<ul>
<li><code>Load_variation</code>, the load of <code>SMIB</code>, with 40 MW and 8 Mvar, raised by 5 MW of constant power
and 1 Mvar from 1 s to 6 s;</li>
<li><code>Load</code> with the other 10 MW and 2 Mvar of the power flow, 40 % constant power, 30 % constant current
and 30 % constant admittance;</li>
<li><code>Load_switch</code> with 10 MW and 2 Mvar from 1 s to 6 s;</li>
<li><code>Load_ExtInput</code> without a load of its own, whose input adds 5 MW of constant power from 1 s on.</li>
</ul>
<p>The first two together draw the load of <code>SMIB</code> and the others nothing before 1 s, so the test starts at
rest on the power flow of <code>SMIB</code>.</p>
</html>"));
end LoadBusFaultVariants;
