within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestFRQTPATSyncGen "Two-machine island integration test of bus-connected FRQTPAT disconnecting a synchronous generator via Breaker"
  extends Modelica.Icons.Example;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60.0)
    "System base power and nominal frequency"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));

  OpenIPSL.Electrical.Machines.PSSE.GENCLS gen1(
    M_b=100e6,
    V_b=100e3,
    H=2.0,
    D=0.0,
    R_a=0.0,
    X_d=0.2,
    P_0=50e6,
    Q_0=0.0,
    v_0=1.0,
    angle_0=0.0)
    "Synchronous generator 1 protected by FRQTPAT"
    annotation (Placement(transformation(extent={{-80,20},{-60,40}})));

  OpenIPSL.Electrical.Events.Breaker breaker(enableTrigger=true)
    "Generator 1 circuit breaker controlled by FRQTPAT"
    annotation (Placement(transformation(extent={{-46,20},{-26,40}})));

  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT relay(
    Tf=0.04,
    FL={58.500, 57.000, 57.000, 0.000},
    FU={60.500, 62.000, 62.000, 100.000},
    TP={300.00, 300.00, 0.20000, 0.20000},
    TB={0.01000, 0.01000, 0.01000, 0.01000},
    monitoredBus=1,
    generatorBus=1,
    generatorId="1")
    "Four-stage FRQTPAT relay measuring bus frequency at BUS1"
    annotation (Placement(transformation(extent={{-46,60},{-26,80}})));

  OpenIPSL.Electrical.Machines.PSSE.GENCLS gen2(
    M_b=100e6,
    V_b=100e3,
    H=2.0,
    D=0.0,
    R_a=0.0,
    X_d=0.2,
    P_0=50e6,
    Q_0=0.0,
    v_0=1.0,
    angle_0=0.0)
    "Remaining synchronous generator maintaining bus voltage after gen1 trips"
    annotation (Placement(transformation(extent={{-80,-40},{-60,-20}})));

  OpenIPSL.Electrical.Buses.Bus BUS1 "Shared bus monitored by FRQTPAT"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  OpenIPSL.Electrical.Loads.PSSE.Load_variation loadStep(
    P_0=100e6,
    Q_0=0.0,
    v_0=1.0,
    angle_0=0.0,
    PQBRAK=0.7,
    characteristic=2,
    t1=1.0,
    d_t=10.0,
    d_P=0.60)
    "100 MW load with +60 MW step at t = 1.0 s driving frequency decay"
    annotation (Placement(transformation(extent={{30,-10},{50,10}})));

equation
  connect(gen1.p, breaker.s) annotation (Line(points={{-60,30},{-46,30}}, color={0,0,255}));
  connect(breaker.r, BUS1.p) annotation (Line(points={{-26,30},{0,30},{0,0}}, color={0,0,255}));
  connect(gen2.p, BUS1.p) annotation (Line(points={{-60,-30},{0,-30},{0,0}}, color={0,0,255}));
  connect(BUS1.p, loadStep.p) annotation (Line(points={{0,0},{40,0}}, color={0,0,255}));
  connect(relay.p, BUS1.p) annotation (Line(points={{-46,70},{-54,70},{-54,50},{0,50},{0,0}}, color={0,0,255}));
  connect(relay.trip, breaker.Trigger) annotation (Line(points={{-26,70},{-20,70},{-20,48},{-36,48},{-36,42}}, color={255,0,255}));

  annotation (
    experiment(StopTime=3.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Two-machine finite-inertia test verifying bus-connected <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> (<code>useFrequencyInput = false</code>) driving <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> on synchronous generator <code>gen1</code>. A <code>+60 MW</code> load step at <code>t = 1.0 s</code> drives bus frequency below <code>57.0 Hz</code>; Stage 3 (<code>FL = 57.0 Hz, TP = 0.20 s, TB = 0.01 s</code>) times out and disconnects <code>gen1</code> cleanly (<code>gen1.P = 0</code>, <code>gen1.Q = 0</code>) while <code>gen2</code> remains online.</p>
</html>"));
end TestFRQTPATSyncGen;
