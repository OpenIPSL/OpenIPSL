within OpenIPSL.Tests.Controls.PSSE.ES;
model EXST1Limits "SMIB system to test the output limits of EXST1: both are reached and left again"
  extends OpenIPSL.Tests.BaseClasses.SMIB;
  OpenIPSL.Electrical.Machines.PSSE.GENROE gENROE(
    Tpd0=5,
    Tppd0=0.07,
    Tpq0=0.9,
    Tppq0=0.09,
    H=4.28,
    D=0,
    Xd=1.84,
    Xq=1.75,
    Xpd=0.41,
    Xpq=0.6,
    Xppd=0.2,
    Xl=0.12,
    S10=0.11,
    S12=0.39,
    angle_0=0.0706207995986839,
    Xppq=0.2,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  Modelica.Blocks.Sources.Constant zero(k=0) annotation (Placement(transformation(extent={{-28,-86},{-40,-74}})));
  Modelica.Blocks.Sources.Pulse stabilizer(
    amplitude=-0.3,
    width=100,
    period=0.5,
    nperiod=1,
    startTime=5) "Signal at the stabilizer input that takes the exciter to its lower limit"
    annotation (Placement(transformation(extent={{-20,-52},{-32,-40}})));
  OpenIPSL.Electrical.Controls.PSSE.ES.EXST1 eXST1(
    V_IMAX=10,
    V_IMIN=-10,
    T_R=0.02,
    T_B=1,
    K_A=80,
    T_A=0.05,
    V_RMAX=8,
    V_RMIN=0,
    K_C=0.2,
    K_F=0.1,
    T_F=1,
    T_C=0.1)
    annotation (Placement(transformation(extent={{-60,-60},{-80,-40}})));
equation
  connect(gENROE.PMECH, gENROE.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,28},{-40,28},{-40,10},{-46,10}},
                                                     color={0,0,127}));
  connect(eXST1.EFD, gENROE.EFD) annotation (Line(points={{-81,-50},{-100,-50},{-100,-10},{-92,-10}},
                                                 color={0,0,127}));
  connect(eXST1.ECOMP, gENROE.ETERM) annotation (Line(points={{-59,-50},{-34,-50},{-34,-6},{-46,-6}},
                                            color={0,0,127}));
  connect(stabilizer.y, eXST1.VOTHSG) annotation (Line(points={{-32.6,-46},{-59,-46}},
                                                               color={0,0,127}));
  connect(zero.y, eXST1.VOEL) annotation (Line(points={{-40.6,-80},{-70,-80},{-70,-61}}, color={0,0,127}));
  connect(eXST1.VUEL, eXST1.VOEL) annotation (Line(points={{-66,-61},{-66,-80},{-70,-80},{-70,-61}},
                                                     color={0,0,127}));
  connect(eXST1.XADIFD, gENROE.XADIFD) annotation (Line(points={{-78,-61},{-78,-68},{-42,-68},{-42,-18},{-46,-18}},
                                                 color={0,0,127}));
  connect(eXST1.EFD0, gENROE.EFD0) annotation (Line(points={{-59,-54},{-38,-54},{-38,-10},{-46,-10}},
                                               color={0,0,127}));
  connect(gENROE.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  annotation (
    experiment(StopTime=15),
    Documentation(info="<html>
<p>The exciter reaches both of its output limits and leaves them again. The parameters are those of the test
<code>EXST1</code>, with <code>V_RMIN=0</code> in place of -3.</p>
<ul>
<li>Upper limit: during the fault from 2 s to 2.15 s the terminal voltage falls, and with it the limit. The output is on
it from 2.07 s until the fault is cleared.</li>
<li>Lower limit: from 5 s to 5.5 s the stabilizer input is -0.3 pu. The output is on the limit from 5.07 s to 5.55 s.</li>
</ul>
<p>The output <code>eXST1.EFD</code> must follow <code>eXST1.Vm1.y</code> again as soon as that signal is back between the
limits, and the voltage of bus <code>LOAD</code> must return to its initial value.</p>
</html>"));
end EXST1Limits;
