within OpenIPSL.Tests.Machines.PSSE;
model CIM5 "PSSE CIM5 induction motor at bus SHUNT of the SMIB test system, started in steady state, through the fault"
  extends OpenIPSL.Tests.BaseClasses.SMIB(
    gENCLS(P_0=17902671.9580135, Q_0=11559899.8696452),
    constantLoad(v_0=0.990570718561679, angle_0=-0.0140416319339916),
    SHUNT(v_0=0.993173764485367, angle_0=-0.0109655580125794),
    FAULT(v_0=0.995260830200301, angle_0=-0.00698755799892328));
  OpenIPSL.Electrical.Machines.PSSE.GENSAL gENSAL(
    Tpd0=5,
    Tppd0=0.07,
    Tppq0=0.09,
    H=4.28,
    D=0,
    Xd=1.84,
    Xq=1.75,
    Xpd=0.41,
    Xppd=0.2,
    Xl=0.12,
    S10=0.11,
    S12=0.39,
    Xppq=0.2,
    R_a=0,
    M_b=100000000,
    P_0=40000000,
    Q_0=6130031.10280319,
    v_0=1,
    angle_0=0.0667458568774647) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  OpenIPSL.Electrical.Machines.PSSE.CIM5 motor(
    M_b=10000000,
    Sup=false,
    Ctrl=false,
    T_nom=0.8,
    D=2,
    P_0=7884675.16560625,
    Q_0=4090572.49098807,
    v_0=0.993173764485367,
    angle_0=-0.0109655580125794,
    s(start=0.00723396729)) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=270,
        origin={40,70})));
equation
  connect(gENSAL.PMECH, gENSAL.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,26},{-42,26},{-42,10},{-46,10}},
        color={0,0,127}));
  connect(gENSAL.EFD, gENSAL.EFD0) annotation (Line(points={{-92,-10},{-100,-10},{-100,-30},{-42,-30},{-42,-10},{-46,-10}},
        color={0,0,127}));
  connect(gENSAL.p, GEN1.p) annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(motor.p, SHUNT.p) annotation (Line(points={{40,60},{40,30}}, color={0,0,255}));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The PSS/E induction motor model <code>Electrical.Machines.PSSE.CIM5</code> at bus <code>SHUNT</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">SMIB</a>, the motor <strong>in service</strong> and running at the start.
The network, the motor data, the load torque (0.8 pu at synchronous speed, quadratic: <code>D = 2</code>) and the power
flow are those of <a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.CIM6\">Tests.Machines.PSSE.CIM6</a>; for this
single-cage motor the two models describe the same machine. It is disturbed by the fault of <code>SMIB</code> from 2 s
to 2.15 s.</p>
<h4>Why this test exists</h4>
<p>No test instantiated <code>CIM5</code> (OpenIPSL/OpenIPSL#485). Its start-up counterpart is
<a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.CIM5Startup\">CIM5Startup</a>.</p>
<h4>What to plot</h4>
<ul>
<li><code>motor.s</code>, <code>motor.P</code> and <code>motor.Q</code>: constant until the fault at 2 s.</li>
<li><code>motor.s</code> and <code>SHUNT.v</code> through the fault.</li>
</ul>
</html>"));
end CIM5;
