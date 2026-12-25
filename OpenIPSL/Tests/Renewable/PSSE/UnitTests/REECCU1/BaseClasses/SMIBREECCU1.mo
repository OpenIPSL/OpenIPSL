within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECCU1.BaseClasses;
partial model SMIBREECCU1
  "REGCA1 and REECCU1 on the SMIB without a plant framework, with a step of the reference Qext and an optional fault"
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(
      R=Xf/10,
      X=Xf,
      t1=if fault then 2 else 100,
      t2=if fault then 2.15 else 101));
  parameter Boolean qflag=true "Reactive current control: true for voltage or Q control, false for constant Q or power factor control";
  parameter Boolean pqflag=false "Priority of the current limit: true for P priority, false for Q priority";
  parameter Real Kqv=0 "Reactive current injection gain of REECCU1";
  parameter OpenIPSL.Types.PerUnit vref0=1.05 "Reference voltage of the reactive current injection; 0 for the initial terminal voltage";
  parameter Real Kvp=0.5 "Proportional gain of the voltage PI";
  parameter Real Kvi=120 "Integral gain of the voltage PI";
  parameter OpenIPSL.Types.Time Tiq=0.02 "Time constant of the lag of the reactive current command with constant Q control";
  parameter OpenIPSL.Types.PerUnit dQext=0.02 "Step of Qext at 1 s";
  parameter Boolean fault=false "A fault at bus FAULT from 2 to 2.15 s";
  parameter OpenIPSL.Types.PerUnit Xf=0.25 "Reactance of the fault at bus FAULT (system base), with R = Xf/10";
  OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1 converter(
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
    Iqrmin=-999) annotation (Placement(transformation(extent={{-90,-20},{-50,20}})));
  OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECCU1 controller(
    pfflag=false,
    vflag=false,
    qflag=qflag,
    pqflag=pqflag,
    Vdip=-99,
    Vup=99,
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
    Kvp=Kvp,
    Kvi=Kvi,
    Tiq=Tiq,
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
    Ip4=1.5,
    T=999,
    SOCini=0.8,
    SOCmax=1,
    SOCmin=0.2) annotation (Placement(transformation(extent={{-160,-20},{-120,20}})));
  Modelica.Blocks.Sources.Step step(height=dQext, startTime=1)
    annotation (Placement(transformation(extent={{-216,-82},{-196,-62}})));
  Modelica.Blocks.Math.Add reference "Initial reactive power plus the step"
    annotation (Placement(transformation(extent={{-190,-76},{-170,-56}})));
  Modelica.Blocks.Sources.Constant auxiliary(k=0) "Auxiliary signal of the active power, not used"
    annotation (Placement(transformation(extent={{-202,-30},{-186,-14}})));
equation
  connect(converter.p, GEN1.p)
    annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
  connect(controller.Iqcmd, converter.Iqcmd)
    annotation (Line(points={{-119.333,11.3333},{-106,11.3333},{-106,11.4286},{-92.8571,11.4286}}, color={0,0,127}));
  connect(controller.Ipcmd, converter.Ipcmd)
    annotation (Line(points={{-119.333,-11.3333},{-106,-11.3333},{-106,-11.4286},{-92.8571,-11.4286}}, color={0,0,127}));
  connect(converter.V_t, controller.Vt)
    annotation (Line(points={{-81.4286,21.4286},{-81.4286,28},{-168,28},{-168,16},{-161.333,16}}, color={0,0,127}));
  connect(converter.Pgen, controller.Pe)
    annotation (Line(points={{-70,21.4286},{-70,32},{-172,32},{-172,10.6667},{-161.333,10.6667}}, color={0,0,127}));
  connect(converter.Qgen, controller.Qgen)
    annotation (Line(points={{-58.5714,21.4286},{-58.5714,36},{-176,36},{-176,5.33333},{-161.333,5.33333}}, color={0,0,127}));
  connect(converter.IQ0, controller.iq0)
    annotation (Line(points={{-87.1429,-21.4286},{-87.1429,-28},{-124,-28},{-124,-21.3333}}, color={0,0,127}));
  connect(converter.IP0, controller.ip0)
    annotation (Line(points={{-78.5714,-21.4286},{-78.5714,-32},{-132,-32},{-132,-21.3333}}, color={0,0,127}));
  connect(converter.V_0, controller.v0)
    annotation (Line(points={{-70,-21.4286},{-70,-36},{-140,-36},{-140,-21.3333}}, color={0,0,127}));
  connect(converter.q_0, controller.q0)
    annotation (Line(points={{-61.4286,-21.4286},{-61.4286,-40},{-148,-40},{-148,-21.3333}}, color={0,0,127}));
  connect(converter.p_0, controller.p0)
    annotation (Line(points={{-52.8571,-21.4286},{-52.8571,-44},{-156,-44},{-156,-21.3333}}, color={0,0,127}));
  connect(converter.p_0, controller.Pref)
    annotation (Line(points={{-52.8571,-21.4286},{-52.8571,-44},{-163,-44},{-163,-5.33333},{-161.333,-5.33333}}, color={0,0,127}));
  connect(auxiliary.y, controller.Paux)
    annotation (Line(points={{-185.2,-22},{-170,-22},{-170,-10.6667},{-161.333,-10.6667}}, color={0,0,127}));
  connect(converter.q_0, reference.u1)
    annotation (Line(points={{-61.4286,-21.4286},{-61.4286,-40},{-194,-40},{-194,-60},{-192,-60}}, color={0,0,127}));
  connect(step.y, reference.u2)
    annotation (Line(points={{-195,-72},{-192,-72}}, color={0,0,127}));
  connect(reference.y, controller.Qext)
    annotation (Line(points={{-169,-66},{-166,-66},{-166,0},{-161.333,0}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(extent={{-220,-100},{100,100}})),
    Documentation(info="<html>
<p>
The network and data shared by the unit tests of
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECCU1\">REECCU1</a>.
</p>
<p>
The converter interface <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> and
the controller are connected without a plant framework, because the framework holds <code>Qext</code> at its initial value
when there is no plant controller. Here <code>Qext</code> is the initial reactive power plus a step of <code>dQext</code> at
1 s. The network is <code>OpenIPSL.Tests.BaseClasses.SMIB</code>; with <code>fault = true</code> a fault through
<code>Xf</code> (and <code>R = Xf/10</code>) is applied at bus FAULT from 2 to 2.15 s. The data of the converter are those of
the REECB1 unit tests, and the voltage dip logic is off. The state of charge starts at 0.4, within its limits of 0.2 and 1:
REECCU1 takes the initial active power, 0.4 pu, off <code>SOCini = 0.8</code>.
</p>
<p>
<code>qflag</code>, <code>pqflag</code>, <code>Kqv</code>, <code>vref0</code>, <code>Kvp</code>, <code>Kvi</code>,
<code>Tiq</code>, <code>dQext</code>, <code>fault</code> and <code>Xf</code> are parameters. By default the controller is in
local voltage control (<code>pfflag = false</code>, <code>vflag = false</code>, <code>qflag = true</code>) with
<code>Qext</code> as the reference, <code>vref0</code> is 0.05 pu above the initial voltage and the injection is off, as in
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECCU1.REECCU1VoltageReference\">REECCU1VoltageReference</a>.
</p>
</html>"));
end SMIBREECCU1;
