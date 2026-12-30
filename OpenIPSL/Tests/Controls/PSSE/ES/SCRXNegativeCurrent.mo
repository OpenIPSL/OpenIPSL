within OpenIPSL.Tests.Controls.PSSE.ES;
model SCRXNegativeCurrent "SCRX with negative field current: a reference drop of 0.5 pu, no crowbar"
  extends OpenIPSL.Tests.BaseClasses.SMIB(pwFault(t1=100, t2=100.15));
  Modelica.Blocks.Sources.Step referenceStep(height=-0.5, startTime=1) "Voltage reference step, through VOTHSG"
    annotation (Placement(transformation(extent={{-28,-98},{-40,-86}})));
  OpenIPSL.Electrical.Machines.PSSE.GENROU gENROU(
    Tpd0=5,
    Tppd0=0.07,
    Tpq0=0.9,
    Tppq0=0.09,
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
    R_a=0,
    Xpp=0.2,
    H=4.28,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  Modelica.Blocks.Sources.Constant zero(k=0) annotation (Placement(transformation(extent={{6,-6},{-6,6}}, origin={-34,-80})));
  OpenIPSL.Electrical.Controls.PSSE.ES.SCRX sCRX(
    T_AT_B=0.1,
    T_B=1,
    K=100,
    E_MIN=-10,
    E_MAX=10,
    C_SWITCH=false,
    r_cr_fd=0,
    T_E=0.005)
    annotation (Placement(transformation(extent={{-60,-60},{-80,-40}})));
equation
  connect(gENROU.PMECH, gENROU.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,32},{-40,32},{-40,10},{-46,10}},
                                                     color={0,0,127}));
  connect(sCRX.EFD, gENROU.EFD) annotation (Line(points={{-81,-50},{-100,-50},{-100,-10},{-92,-10}},
                                            color={0,0,127}));
  connect(gENROU.ETERM, sCRX.ECOMP) annotation (Line(points={{-46,-6},{-34,-6},{-34,-50},{-59,-50}},
                                         color={0,0,127}));
  connect(sCRX.XADIFD, gENROU.XADIFD) annotation (Line(points={{-78,-61},{-78,-68},{-42,-68},{-42,-18},{-46,-18}},
                                                color={0,0,127}));
  connect(sCRX.EFD0, gENROU.EFD0) annotation (Line(points={{-59,-54},{-38,-54},{-38,-10},{-46,-10}},
                                          color={0,0,127}));
  connect(gENROU.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(sCRX.VOTHSG, referenceStep.y) annotation (Line(points={{-59,-46},{-54,-46},{-54,-92},{-40.6,-92}}, color={0,0,127}));
  connect(sCRX.VUEL, zero.y) annotation (Line(points={{-66,-61},{-66,-80},{-40.6,-80}}, color={0,0,127}));
  connect(sCRX.VOEL, zero.y) annotation (Line(points={{-70,-61},{-70,-80},{-40.6,-80}}, color={0,0,127}));
  annotation (
    experiment(StopTime=2.5, Interval=0.001, Tolerance=1e-06),
    Documentation(info="<html>
<p>
Shows the negative current logic of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.ES.SCRX\">SCRX</a> without a crowbar
(<code>r_cr_fd = 0</code>): the exciter carries negative field current. The voltage reference drops by 0.5 pu at 1 s and the
machine loses its field. The field current is negative from 1.3 s to 1.7 s and again from 2.0 s, and the field voltage stays
the regulator's, between -7.0 and -10.1 pu, all the while. The run ends at 2.5 s: later the field is reversed and the terminal
voltage grows beyond any realistic value, in PSS/E too.
</p>
<p>
Plot <code>gENROU.EFD</code>, <code>gENROU.XADIFD</code>, <code>gENROU.ETERM</code> and <code>gENROU.PELEC</code> for 2.5 s and compare
them with PSS/E on the same network, data and step. The base class's fault is moved beyond the end of the run.
</p>
</html>"));
end SCRXNegativeCurrent;
