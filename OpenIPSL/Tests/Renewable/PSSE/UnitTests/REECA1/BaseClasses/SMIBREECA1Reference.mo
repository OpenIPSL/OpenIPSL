within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses;
partial model SMIBREECA1Reference
  "REGCA1 and REECA1 on the SMIB without a plant framework, with a step of the reference Qext"
  extends OpenIPSL.Tests.BaseClasses.SMIB(SysData(fn=60), pwFault(
      R=1,
      X=1,
      t1=100,
      t2=101));
  parameter Boolean pfflag=false "Reference of the reactive power: true for the power factor, false for Qext";
  parameter Real Kqv=0 "Reactive current injection gain of REECA1";
  parameter OpenIPSL.Types.PerUnit vref0=1.05 "Reference voltage of the reactive current injection; 0 for the initial terminal voltage";
  parameter OpenIPSL.Types.PerUnit dQext=0.02 "Step of Qext at 1 s";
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
  OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1 controller(
    pfflag=pfflag,
    vflag=false,
    qflag=true,
    pqflag=false,
    pflag=false,
    Iq1=1.5,
    Vq1=0,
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
    Vdip=-99,
    Vup=99,
    Trv=0.02,
    dbd1=0,
    dbd2=0,
    Kqv=Kqv,
    vref0=vref0,
    Tp=0.05,
    Qmax=0.5,
    Qmin=-0.5,
    Vmax=1.1,
    Vmin=0.9,
    Kvp=0.5,
    Kvi=120,
    Tiq=0.02,
    Imax=1.1,
    Tpord=0.04) annotation (Placement(transformation(extent={{-160,-20},{-120,20}})));
  Modelica.Blocks.Sources.Step step(height=dQext, startTime=1)
    annotation (Placement(transformation(extent={{-216,-82},{-196,-62}})));
  Modelica.Blocks.Math.Add reference "Initial reactive power plus the step"
    annotation (Placement(transformation(extent={{-190,-76},{-170,-56}})));
  Modelica.Blocks.Sources.Constant speed(k=1)
    annotation (Placement(transformation(extent={{-216,-24},{-196,-4}})));
equation
  connect(converter.p, GEN1.p)
    annotation (Line(points={{-50,0},{-30,0}}, color={0,0,255}));
  connect(controller.Iqcmd, converter.Iqcmd)
    annotation (Line(points={{-119.333,11.3333},{-106,11.3333},{-106,11.4286},{-92.8571,11.4286}}, color={0,0,127}));
  connect(controller.Ipcmd, converter.Ipcmd)
    annotation (Line(points={{-119.333,-11.3333},{-106,-11.3333},{-106,-11.4286},{-92.8571,-11.4286}}, color={0,0,127}));
  connect(converter.V_t, controller.Vt)
    annotation (Line(points={{-81.4286,21.4286},{-81.4286,28},{-168,28},{-168,13.3333},{-161.333,13.3333}}, color={0,0,127}));
  connect(converter.Pgen, controller.Pe)
    annotation (Line(points={{-70,21.4286},{-70,32},{-172,32},{-172,8},{-161.333,8}}, color={0,0,127}));
  connect(converter.Qgen, controller.Qgen)
    annotation (Line(points={{-58.5714,21.4286},{-58.5714,36},{-176,36},{-176,2.66667},{-161.333,2.66667}}, color={0,0,127}));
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
    annotation (Line(points={{-52.8571,-21.4286},{-52.8571,-44},{-163,-44},{-163,-8},{-161.333,-8}}, color={0,0,127}));
  connect(converter.q_0, reference.u1)
    annotation (Line(points={{-61.4286,-21.4286},{-61.4286,-40},{-194,-40},{-194,-60},{-192,-60}}, color={0,0,127}));
  connect(step.y, reference.u2)
    annotation (Line(points={{-195,-72},{-192,-72}}, color={0,0,127}));
  connect(reference.y, controller.Qext)
    annotation (Line(points={{-169,-66},{-166,-66},{-166,-2.66667},{-161.333,-2.66667}}, color={0,0,127}));
  connect(speed.y, controller.Wg)
    annotation (Line(points={{-195,-14},{-180,-14},{-180,-13.3333},{-161.333,-13.3333}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(extent={{-220,-100},{100,100}})),
    Documentation(info="<html>
<p>
The network and data shared by the unit tests of the reference of
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a> with local voltage control
(<code>vflag = false</code>, <code>qflag = true</code>).
</p>
<p>
The converter interface <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> and
the controller are connected without a plant framework, because the framework holds <code>Qext</code> at its initial value
when there is no plant controller. Here <code>Qext</code> is the initial reactive power plus a step of <code>dQext</code> at
1 s. The network is <code>OpenIPSL.Tests.BaseClasses.SMIB</code>, without a fault, and the data of the two models are those of
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1VoltageControl\">REECA1VoltageControl</a>. The
voltage dip logic is off.
</p>
<p>
<code>pfflag</code>, <code>Kqv</code>, <code>vref0</code> and <code>dQext</code> are parameters. By default <code>Qext</code>
is the reference, <code>vref0</code> is 0.05 pu above the initial voltage and the injection is off, as in
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1VoltageReference\">REECA1VoltageReference</a>; in
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1PowerFactorReference\">REECA1PowerFactorReference</a>
<code>pfflag</code> is true.
</p>
</html>"));
end SMIBREECA1Reference;
