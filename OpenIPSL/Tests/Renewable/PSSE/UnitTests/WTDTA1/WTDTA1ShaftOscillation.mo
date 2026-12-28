within OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1;
model WTDTA1ShaftOscillation
  "A fault makes the shaft of WTDTA1 oscillate, and the plant's power with it"
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(
      R=0.01,
      X=0.1,
      t1=2,
      t2=2.15));
  parameter OpenIPSL.Types.PerUnit DAMP=0 "Machine damping factor of WTDTA1";
  Electrical.Renewables.PSSE.Wind wind(
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582.037,
    v_0=1,
    angle_0=0.0706207996,
    QFunctionality=1,
    PFunctionality=0,
    TOscillation=1,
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
      pqflag=false,
      Vdip=-99,
      Vup=99,
      Trv=0.02,
      dbd1=0,
      dbd2=0,
      Kqv=0,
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
      DriveTrain(
      H=5.3,
      DAMP=DAMP,
      Htfrac=0.92,
      Freq1=2.132,
      Dshaft=1),
    W0=0) annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
equation
  connect(wind.pwPin, GEN1.p)
    annotation (Line(points={{-40,0},{-30,0}}, color={0,0,255}));
  annotation (experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The torsional oscillation of the drive train
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.WindDriveTrain.WTDTA1\">WTDTA1</a> after a fault, and its effect on the
plant's power. WTDTA1 is used with
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> and
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a> at bus GEN1 of
<code>OpenIPSL.Tests.BaseClasses.SMIB</code>, the network of the library's PSS/E tests, 40 MW at 1.0 pu on a 100 MVA
machine base. With <code>TOscillation = 1</code> the generator speed multiplies the active power order of REECA1; with 0, as in the
library's other tests of WTDTA1, the drive train has no effect on the plant. REECA1 has no voltage dip logic
(<code>Vdip = -99</code>, <code>Vup = 99</code>) and no reactive current injection (<code>Kqv = 0</code>). A fault at bus FAULT
through <code>R + jX = 0.01 + j0.1</code> pu lasts from 2 to 2.15 s.
</p>
<p>
After the fault the generator speed oscillates at 2.15 Hz with a damping of 2.4 %, as in PSS/E 36.2.1 (a damped sinusoid with a quadratic
trend, fitted from 2.6 to 5.5 s); the largest difference from PSS/E is 2.5e-4 pu. The parameter <code>Freq1</code> = 2.132 Hz sets the
stiffness of the shaft. With the same shaft torque on the turbine and on the generator and with a constant
aerodynamic power, the equations of WTDTA1 before this test was added, the damping was 4.2 % and the difference 7.1e-3 pu.
The PSS/E twin is the unit test <code>ut_wtdta1</code>.
</p>
<p>
Simulate for 10 s and plot <code>wind.DriveTrain.wg</code>, <code>wind.DriveTrain.wt</code> and
<code>wind.RenewableGenerator.Pgen</code>.
</p>
</html>"));
end WTDTA1ShaftOscillation;
