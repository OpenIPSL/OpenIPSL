within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestFRQTPATSyncGen "FRQTPAT disconnecting a synchronous generator through a Breaker, on the SMIB test system"
  extends OpenIPSL.Tests.BaseClasses.SMIB(GEN1(v_0=gen1.v_0, angle_0=gen1.angle_0));
  OpenIPSL.Electrical.Machines.PSSE.GENCLS gen1(
    H=6.0,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1,
    angle_0=0.0706207995986839,
    omega(fixed=true)) "Generator protected by FRQTPAT"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  OpenIPSL.Electrical.Events.Breaker breaker(enableTrigger=true) "Generator circuit breaker opened by FRQTPAT"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT relay(
    FL={49.9, 49.5},
    FU={50.2, 50.5},
    TP={0.10, 0.10},
    TB={0.02, 0.02},
    monitoredBus=1,
    generatorBus=1,
    generatorId="1") "Two-stage under/over-frequency generator trip relay measuring the frequency at GEN1"
    annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
equation
  connect(gen1.p, breaker.s) annotation (Line(points={{-80,0},{-70,0}}, color={0,0,255}));
  connect(breaker.r, GEN1.p) annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
  connect(relay.p, GEN1.p) annotation (Line(points={{-70,40},{-76,40},{-76,20},{-30,20},{-30,0}}, color={0,0,255}));
  connect(relay.trip, breaker.Trigger) annotation (Line(points={{-50,40},{-44,40},{-44,16},{-60,16},{-60,12}}, color={255,0,255}));
  annotation (
    experiment(StopTime=5, Tolerance=1e-6),
    Documentation(info="<html>
<p>Test of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> measuring the frequency at its bus and driving a <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> on a classical generator (<code>GENCLS</code>, the data of <a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.GENCLS\">Tests.Machines.PSSE.GENCLS</a>), built on <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">Tests.BaseClasses.SMIB</a>, the network of the library's PSS/E tests.</p>
<p>The bolted fault at bus <code>FAULT</code> from 2.0 s to 2.15 s makes the generator swing against the infinite bus: the frequency at <code>GEN1</code> rises to about 50.13 Hz and then falls below 49.9 Hz at about 2.51 s. Stage 1 (<code>FL</code> = 49.9 Hz, <code>TP</code> = 0.10 s, <code>TB</code> = 0.02 s) picks up there and trips the generator 0.12 s later, at about 2.63 s; its over-frequency limit, 50.2 Hz, and both limits of stage 2 are not reached. The angle steps at <code>GEN1</code> when the fault is applied and cleared are left out of the measured frequency, as PSS&reg;E leaves them out; PSS&reg;E 36.2.1 trips the generator at 2.627 s on the same network and data (loads converted to constant current for P and constant admittance for Q, as <code>Load_variation</code> holds them).</p>
<p>Simulate for 5 s and plot <code>relay.trip</code>, <code>relay.f</code>, <code>gen1.P</code>, <code>gen1.Q</code> and <code>GEN1.v</code>.</p>
</html>"));
end TestFRQTPATSyncGen;
