within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1.BaseClasses;
partial model SMIBREECB1
  "REGCA1 and REECB1 on the SMIB through a fault at bus FAULT, with the data that the REECB1 unit tests change as parameters"
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(
      R=Xf/10,
      X=Xf,
      t1=2,
      t2=2.15));
  parameter Boolean pqflag=true "Priority of the current limit: true for P priority, false for Q priority";
  parameter Real Kqv=5 "Reactive current injection gain of REECB1";
  parameter OpenIPSL.Types.PerUnit Vdip=0.9 "Voltage below which REECB1 is in a voltage dip";
  parameter OpenIPSL.Types.PerUnit Vup=1.1 "Voltage above which REECB1 is in a voltage dip";
  parameter OpenIPSL.Types.PerUnit vref0=0 "Reference voltage of the reactive current injection; 0 for the initial terminal voltage";
  parameter OpenIPSL.Types.Time Tiq=0.02 "Time constant of the lag of the reactive current command with constant Q control";
  parameter OpenIPSL.Types.PerUnit Xf=0.15 "Reactance of the fault at bus FAULT (system base), with R = Xf/10";
  Electrical.Renewables.PSSE.PV pv(
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582.037,
    v_0=1,
    angle_0=0.0706207996,
    QFunctionality=1,
    PFunctionality=0,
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
    redeclare OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1
      RenewableController(
      pqflag=pqflag,
      Vdip=Vdip,
      Vup=Vup,
      Trv=0.02,
      dbd1=0,
      dbd2=0,
      Kqv=Kqv,
      Iqh1=1.5,
      Iql1=-1.5,
      vref0=vref0,
      Tp=0.05,
      Qmax=0.5,
      Qmin=-0.5,
      Vmax=1.1,
      Vmin=0.9,
      Kqp=0,
      Kqi=0.1,
      Kvp=0,
      Kvi=0,
      Tiq=Tiq,
      dPmax=99,
      dPmin=-99,
      Pmax=1,
      Pmin=0,
      Imax=1.1,
      Tpord=0.04),
    redeclare OpenIPSL.Electrical.Renewables.PSSE.PlantController.REPCA1
      PlantController) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
equation
  connect(pv.pwPin, GEN1.p)
    annotation (Line(points={{-40,0},{-30,0}}, color={0,0,255}));
  annotation (Documentation(info="<html>
<p>
The network and data shared by the unit tests of the electrical controller
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1\">REECB1</a>.
The converter interface
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> and REECB1, in the plant
framework <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.PV\">PV</a>, are at bus GEN1 of
<code>OpenIPSL.Tests.BaseClasses.SMIB</code>, the network of the library's PSS/E tests, 40 MW at 1.0 pu on a 100 MVA
machine base, without a plant controller. A fault at bus FAULT through <code>R + jX = Xf/10 + jXf</code> lasts from 2 to
2.15 s.
</p>
<p>
The network, the fault and the data are those of
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses.SMIBREECA1\">SMIBREECA1</a>, the base class
of the REECA1 tests, as far as REECB1 has the parameters, so that the tests of the two controllers can be compared. The
low voltage power logic of REGCA1 is off, its low voltage active current management starts below 0.3 pu and its high
voltage reactive current management above 2 pu, so that the currents are limited by REECB1. The tests change
<code>pqflag</code>, <code>Kqv</code>, <code>Vdip</code>, <code>Vup</code> and <code>Xf</code>, and choose the control
with <code>QFunctionality</code> and the gains of the two PI controllers. <code>vref0</code> and <code>Tiq</code> are
parameters too, as in the base class of the REECA1 tests, changed by
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1.REECB1VoltageInjection\">REECB1VoltageInjection</a>.
</p>
</html>"));
end SMIBREECB1;
