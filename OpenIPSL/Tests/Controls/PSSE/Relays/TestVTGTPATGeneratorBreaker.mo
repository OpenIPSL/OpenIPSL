within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestVTGTPATGeneratorBreaker "VTGTPAT disconnecting a converter-interfaced generator (REGCA1 and REECA1) through a GeneratorBreaker, on the SMIB test system"
  extends OpenIPSL.Tests.BaseClasses.SMIB(
    SysData(fn=60),
    GEN1(v_0=wind.v_0, angle_0=wind.angle_0),
    pwFault(
      R=0.015,
      X=0.15,
      t1=2,
      t2=2.15));
  Electrical.Renewables.PSSE.Wind wind(
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582.037,
    v_0=1,
    angle_0=0.0706207996,
    QFunctionality=1,
    PFunctionality=0,
    TOscillation=0,
    redeclare OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1
      RenewableGenerator(
      Lvplsw=false,
      Tg=0.02,
      rrpwr=10,
      Brkpt=0.9,
      Zerox=0.5,
      Lvpl1=1.22,
      Volim=2,
      lvpnt1=0.3,
      lvpnt0=0.2,
      Iolim=-1.3,
      Tfltr=0.02,
      Khv=0.7,
      Iqrmax=999,
      Iqrmin=-999),
    redeclare OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1
      RenewableController(
      pqflag=true,
      Vdip=0.9,
      Vup=1.1,
      Trv=0.02,
      dbd1=0,
      dbd2=0,
      Kqv=5,
      Iqh1=1.5,
      Iql1=-1.5,
      vref0=0,
      Iqfrz=0,
      Thld=0,
      Tp=0.05,
      Qmax=0.5,
      Qmin=-0.5,
      Vmax=1.1,
      Vmin=0.9,
      Kqp=0,
      Kqi=0.1,
      Kvp=0,
      Kvi=0,
      Vbias=0,
      Tiq=0.02,
      dPmax=99,
      dPmin=-99,
      Pmax=1,
      Pmin=0,
      Imax=1.1,
      Tpord=0.04,
      Vq1=0,
      Iq1=1.5,
      Vq2=0.5,
      Iq2=1.5,
      Vq3=1,
      Iq3=1.5,
      Vq4=2,
      Iq4=1.5,
      Vp1=0,
      Ip1=1.5,
      Vp2=0.5,
      Ip2=1.5,
      Vp3=1,
      Ip3=1.5,
      Vp4=2,
      Ip4=1.5),
    redeclare OpenIPSL.Electrical.Renewables.PSSE.PlantController.REPCA1
      PlantController,
    redeclare OpenIPSL.Electrical.Renewables.PSSE.WindDriveTrain.WTDTA1
      DriveTrain,
    W0=0) "Converter-interfaced generator protected by VTGTPAT, the data of the REECA1 unit tests"
    annotation (Placement(transformation(extent={{-100,-10},{-80,10}})));
  OpenIPSL.Electrical.Events.GeneratorBreaker generatorBreaker(isCurrentSource=true, enableTrigger=true)
    "Generator circuit breaker opened by VTGTPAT"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT relay(
    VL={0.80},
    VU={1.20},
    TP={0.10},
    TB={0.02},
    monitoredBus=1,
    generatorBus=1,
    generatorId="1") "Under/over-voltage generator trip relay monitoring GEN1"
    annotation (Placement(transformation(extent={{-70,30},{-50,50}})));
equation
  connect(wind.pwPin, generatorBreaker.gen) annotation (Line(points={{-80,0},{-70,0}}, color={0,0,255}));
  connect(generatorBreaker.bus, GEN1.p) annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
  connect(relay.p, GEN1.p) annotation (Line(points={{-70,40},{-76,40},{-76,20},{-30,20},{-30,0}}, color={0,0,255}));
  connect(relay.trip, generatorBreaker.Trigger) annotation (Line(points={{-50,40},{-44,40},{-44,16},{-60,16},{-60,12}}, color={255,0,255}));
  annotation (
    experiment(StopTime=6, Interval=0.001, Tolerance=1e-6),
    Documentation(info="<html>
<p>Test of <a href=\"modelica://OpenIPSL.Electrical.Events.GeneratorBreaker\">GeneratorBreaker</a> with <code>isCurrentSource = true</code>, opened by <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a>, on a converter-interfaced generator: <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> and <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a>, 40 MW at 1.0 pu, with the data of <a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses.SMIBREECA1\">the REECA1 unit tests</a>, built on <a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">Tests.BaseClasses.SMIB</a>, the network of the library's PSS/E tests.</p>
<p>The fault at bus <code>FAULT</code> through 0.015 + j0.15 pu from 2.0 s to 2.15 s takes the voltage at <code>GEN1</code> to 0.41 pu and holds it between 0.67 and 0.71 pu, below <code>VL</code> = 0.80 pu. The relay picks up at 2.0 s, its pickup timer expires at 2.10 s (<code>TP</code> = 0.10 s) and its breaker timer at 2.12 s (<code>TB</code> = 0.02 s), when the breaker opens: the current into <code>GEN1</code> goes to zero, and the converter, now isolated, sees the voltage source of <code>vIsolated</code> = 1 pu at angle 0 at its terminal. The network then carries the load from the infinite bus alone.</p>
<p>PSS&reg;E 36.2.1 trips the machine at 2.12 s on the same network and data (loads converted to constant current for P and constant admittance for Q) and removes it; the voltages at <code>GEN1</code> and <code>FAULT</code> and the power of <code>GEN2</code> after the trip are those of the network without the machine, as here.</p>
<p>Simulate for 6 s and plot <code>relay.trip</code>, <code>generatorBreaker.P_bus</code>, <code>generatorBreaker.Q_bus</code>, <code>GEN1.v</code> and <code>FAULT.v</code>.</p>
</html>"));
end TestVTGTPATGeneratorBreaker;
