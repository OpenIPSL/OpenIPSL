within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestVTGTPATSyncGen "SMIB integration test of VTGTPAT disconnecting a synchronous generator via Breaker"
  extends Modelica.Icons.Example;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60.0)
    "System base power and nominal frequency"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));

  OpenIPSL.Electrical.Machines.PSSE.GENCLS gen1(
    M_b=100e6,
    V_b=100e3,
    H=5.0,
    D=2.0,
    R_a=0.0,
    X_d=0.2,
    P_0=50e6,
    Q_0=1.25078223e6,
    v_0=1.0,
    angle_0=0.0500208568)
    "Synchronous generator protected by VTGTPAT"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));

  OpenIPSL.Electrical.Events.Breaker breaker(enableTrigger=true)
    "Generator circuit breaker controlled by VTGTPAT"
    annotation (Placement(transformation(extent={{-46,-10},{-26,10}})));

  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT relay(
    VL={0.70},
    VU={1.20},
    TP={0.15},
    TB={0.05},
    monitoredBus=1,
    generatorBus=1,
    generatorId="1")
    "Under/over-voltage generator trip relay monitoring GEN1"
    annotation (Placement(transformation(extent={{-46,34},{-26,54}})));

  OpenIPSL.Electrical.Buses.Bus GEN1 "Generator terminal bus"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  OpenIPSL.Electrical.Events.PwFault pwFault(R=0.0, X=0.05, t1=1.0, t2=1.25)
    "Three-phase fault at GEN1 from 1.0 s to 1.25 s"
    annotation (Placement(transformation(extent={{-10,-56},{10,-36}})));

  OpenIPSL.Electrical.Branches.PwLine line(R=0.0, X=0.1, G=0.0, B=0.0)
    "Lossless transmission line connecting GEN1 to infinite bus"
    annotation (Placement(transformation(extent={{22,-10},{42,10}})));

  OpenIPSL.Electrical.Buses.Bus GEN2 "Infinite bus"
    annotation (Placement(transformation(extent={{54,-10},{74,10}})));

  OpenIPSL.Electrical.Machines.PSSE.GENCLS infBus(
    M_b=100e6,
    V_b=100e3,
    H=0.0,
    D=0.0,
    R_a=0.0,
    X_d=1e-4,
    P_0=-50e6,
    Q_0=1.25078223e6,
    v_0=1.0,
    angle_0=0.0)
    "Infinite bus slack source"
    annotation (Placement(transformation(extent={{104,-10},{84,10}})));

equation
  connect(gen1.p, breaker.s) annotation (Line(points={{-60,0},{-46,0}}, color={0,0,255}));
  connect(breaker.r, GEN1.p) annotation (Line(points={{-26,0},{0,0}}, color={0,0,255}));
  connect(relay.p, GEN1.p) annotation (Line(points={{-46,44},{-54,44},{-54,24},{0,24},{0,0}}, color={0,0,255}));
  connect(relay.trip, breaker.Trigger) annotation (Line(points={{-26,44},{-20,44},{-20,20},{-36,20},{-36,12}}, color={255,0,255}));
  connect(pwFault.p, GEN1.p) annotation (Line(points={{-8,-46},{-8,0},{0,0}}, color={0,0,255}));
  connect(GEN1.p, line.p) annotation (Line(points={{0,0},{23,0}}, color={0,0,255}));
  connect(line.n, GEN2.p) annotation (Line(points={{41,0},{64,0}}, color={0,0,255}));
  connect(GEN2.p, infBus.p) annotation (Line(points={{64,0},{84,0}}, color={0,0,255}));

  annotation (
    experiment(StopTime=2.5, Tolerance=1e-6),
    Documentation(info="<html>
<p>Single-machine infinite-bus test verifying <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> driving <a href=\"modelica://OpenIPSL.Electrical.Events.Breaker\">Breaker</a> on a synchronous generator (<code>GENCLS</code>). A fault at <code>GEN1</code> from <code>1.0 s</code> to <code>1.25 s</code> depresses <code>GEN1.v</code> below <code>VL = 0.70 pu</code>, causing pickup timeout at <code>1.15 s</code> (<code>TP = 0.15 s</code>) and generator disconnection at <code>1.20 s</code> (<code>TB = 0.05 s</code>) with zero generator current thereafter.</p>
</html>"));
end TestVTGTPATSyncGen;
