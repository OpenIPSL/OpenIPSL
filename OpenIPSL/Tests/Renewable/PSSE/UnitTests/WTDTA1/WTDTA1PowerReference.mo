within OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1;
model WTDTA1PowerReference
  "A step of the active power reference moves the shaft of WTDTA1"
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(t1=100, t2=101));
  parameter OpenIPSL.Types.PerUnit DAMP=0 "Machine damping factor of WTDTA1";
  Electrical.Renewables.PSSE.InverterInterface.REGCA1 renewableGenerator(
      M_b=100000000,
      P_0=40000000,
      Q_0=5416582.037,
      v_0=1,
      angle_0=0.0706207996,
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
      Iqrmin=-999)
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  Electrical.Renewables.PSSE.ElectricalController.REECA1 renewableController(
      pfflag=false,
      vflag=false,
      qflag=false,
      pflag=true,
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
      Ip4=1.5)
    annotation (Placement(transformation(extent={{-92,-10},{-72,10}})));
  Electrical.Renewables.PSSE.WindDriveTrain.WTDTA1 driveTrain(
    H=5.3,
    DAMP=DAMP,
    Htfrac=0.92,
    Freq1=2.132,
    Dshaft=1) annotation (Placement(transformation(extent={{-92,-60},{-72,-40}})));
  Modelica.Blocks.Sources.Pulse Pref(
    amplitude=0.1,
    width=3,
    period=100,
    nperiod=1,
    offset=0.4,
    startTime=2) "Active power reference: 0.1 pu more from 2 to 5 s"
    annotation (Placement(transformation(extent={{-130,-20},{-110,0}})));
  Modelica.Blocks.Sources.Constant slip(k=0) "Initial slip"
    annotation (Placement(transformation(extent={{-130,-80},{-110,-60}})));
equation
  connect(renewableController.Iqcmd, renewableGenerator.Iqcmd)
    annotation (Line(points={{-71.6667,5.6667},{-61.4286,5.7143}},
        color={0,0,127}));
  connect(renewableController.Ipcmd, renewableGenerator.Ipcmd)
    annotation (Line(points={{-71.6667,-5.6667},{-61.4286,-5.7143}},
        color={0,0,127}));
  connect(renewableGenerator.V_t, renewableController.Vt)
    annotation (Line(points={{-55.7143,10.7143},{-55.7143,16},{-96,16},{-96,6.6667},{-92.6667,6.6667}},
        color={0,0,127}));
  connect(renewableGenerator.Pgen, renewableController.Pe)
    annotation (Line(points={{-50,10.7143},{-50,20},{-100,20},{-100,4},{-92.6667,4}},
        color={0,0,127}));
  connect(renewableGenerator.Qgen, renewableController.Qgen)
    annotation (Line(points={{-44.2857,10.7143},{-44.2857,24},{-104,24},{-104,1.3333},{-92.6667,1.3333}},
        color={0,0,127}));
  connect(renewableGenerator.q_0, renewableController.Qext)
    annotation (Line(points={{-45.7143,-10.7143},{-45.7143,-26},{-104,-26},{-104,-1.3333},{-92.6667,-1.3333}},
        color={0,0,127}));
  connect(Pref.y, renewableController.Pref)
    annotation (Line(points={{-109,-10},{-100,-10},{-100,-4},{-92.6667,-4}},
        color={0,0,127}));
  connect(driveTrain.wg, renewableController.Wg)
    annotation (Line(points={{-71.1667,-55},{-64,-55},{-64,-34},{-96,-34},{-96,-6.6667},{-92.6667,-6.6667}},
        color={0,0,127}));
  connect(renewableGenerator.IQ0, renewableController.iq0)
    annotation (Line(points={{-58.5714,-10.7143},{-58.5714,-14},{-74,-14},{-74,-10.6667}},
        color={0,0,127}));
  connect(renewableGenerator.IP0, renewableController.ip0)
    annotation (Line(points={{-54.2857,-10.7143},{-54.2857,-18},{-78,-18},{-78,-10.6667}},
        color={0,0,127}));
  connect(renewableGenerator.V_0, renewableController.v0)
    annotation (Line(points={{-50,-10.7143},{-50,-22},{-82,-22},{-82,-10.6667}},
        color={0,0,127}));
  connect(renewableGenerator.q_0, renewableController.q0)
    annotation (Line(points={{-45.7143,-10.7143},{-45.7143,-26},{-86,-26},{-86,-10.6667}},
        color={0,0,127}));
  connect(renewableGenerator.p_0, renewableController.p0)
    annotation (Line(points={{-41.4286,-10.7143},{-41.4286,-30},{-90,-30},{-90,-10.6667}},
        color={0,0,127}));
  connect(renewableGenerator.p_0, driveTrain.Pm)
    annotation (Line(points={{-41.4286,-10.7143},{-41.4286,-30},{-100,-30},{-100,-45},{-93.6667,-45}},
        color={0,0,127}));
  connect(renewableGenerator.Pgen, driveTrain.Pe)
    annotation (Line(points={{-50,10.7143},{-50,20},{-36,20},{-36,-74},{-100,-74},{-100,-55},{-93.6667,-55}},
        color={0,0,127}));
  connect(renewableGenerator.p_0, driveTrain.P0)
    annotation (Line(points={{-41.4286,-10.7143},{-41.4286,-66},{-77,-66},{-77,-61.6667}},
        color={0,0,127}));
  connect(slip.y, driveTrain.W_0)
    annotation (Line(points={{-109,-70},{-87,-70},{-87,-61.6667}},
        color={0,0,127}));
  connect(renewableGenerator.p, GEN1.p)
    annotation (Line(points={{-40,0},{-30,0}},
        color={0,0,255}));
  annotation (Diagram(coordinateSystem(extent={{-140,-100},{120,100}})), experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The plant of <a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1ShaftOscillation\">WTDTA1ShaftOscillation</a>,
with a step of the active power reference in place of the fault: the reference <code>Pref</code> of REECA1 rises by 0.1 pu (10 MW) at 2 s
and falls back at 5 s. REGCA1, REECA1 and WTDTA1 are connected here as in
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.Wind\">Wind</a>, which has no input for the reference.
</p>
<p>
The torque of the turbine stays, so both speeds fall while the reference is up, and the oscillation of the shaft lies on top. The largest
difference of the generator speed from PSS/E 36.2.1 is 8.5e-5 pu, with <code>DAMP = 2</code> 3.9e-5 pu. With the equations of WTDTA1 before
the correction of its torques it was 7.7e-3 pu. In PSS/E the event is a step of the power reference of the renewable machine, with the data of the
unit test <code>ut_wtdta1</code>.
</p>
<p>
Simulate for 10 s and plot <code>driveTrain.wg</code>, <code>driveTrain.wt</code> and <code>renewableGenerator.Pgen</code>.
</p>
</html>"));
end WTDTA1PowerReference;
