within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestVTGTPATSyncGen "VTGTPAT disconnecting a synchronous generator through a Breaker, on the SMIB test system"
  extends OpenIPSL.Tests.BaseClasses.SMIB(GEN1(v_0=gen1.v_0, angle_0=gen1.angle_0));
  OpenIPSL.Electrical.Machines.PSSE.GENCLS gen1(
    H=6.0,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1,
    angle_0=0.0706207995986839,
    omega(fixed=true)) "Generator protected by VTGTPAT"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  OpenIPSL.Electrical.Events.Breaker breaker(enableTrigger=true) "Generator circuit breaker opened by VTGTPAT"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT relay(
    VL={0.70},
    VU={1.20},
    TP={0.10},
    TB={0.02},
    monitoredBus=1,
    generatorBus=1,
    generatorId="1") "Under/over-voltage generator trip relay monitoring GEN1"
    annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
equation
  connect(gen1.p, breaker.s) annotation (Line(points={{-80,0},{-70,0}}, color={0,0,255}));
  connect(breaker.r, GEN1.p) annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
  connect(relay.p, GEN1.p) annotation (Line(points={{-70,40},{-76,40},{-76,20},{-30,20},{-30,0}}, color={0,0,255}));
  connect(relay.trip, breaker.Trigger) annotation (Line(points={{-50,40},{-44,40},{-44,16},{-60,16},{-60,12}}, color={255,0,255}));
  annotation (
    experiment(StopTime=5, Tolerance=1e-6),
    Documentation(info="<html>
<p>Test of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> driving a <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> on a classical generator (<code>GENCLS</code>, the data of <a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.GENCLS\">Tests.Machines.PSSE.GENCLS</a>), built on <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">Tests.BaseClasses.SMIB</a>, the network of the library's PSS/E tests.</p>
<p>The bolted fault at bus <code>FAULT</code> from 2.0 s to 2.15 s holds the voltage at <code>GEN1</code> at about 0.62 pu, below <code>VL</code> = 0.70 pu. The relay picks up at 2.0 s, its pickup timer expires at 2.10 s (<code>TP</code> = 0.10 s) and its breaker timer at 2.12 s (<code>TB</code> = 0.02 s), when the breaker opens and the generator current goes to zero, before the fault is cleared. PSS&reg;E 36.2.1 trips the generator at 2.12 s on the same network and data (loads converted to constant current for P and constant admittance for Q, as <code>Load_variation</code> holds them).</p>
<p>Simulate for 5 s and plot <code>relay.trip</code>, <code>gen1.P</code>, <code>gen1.Q</code>, <code>GEN1.v</code> and <code>FAULT.v</code>.</p>
</html>"));
end TestVTGTPATSyncGen;
