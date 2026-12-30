within OpenIPSL.Tests.Controls.PSSE.ES;
model EXNINegativeCurrent "EXNI with negative field current: a reference drop of 0.3 pu, crowbar ratio 10"
  extends OpenIPSL.Tests.BaseClasses.SMIB(pwFault(t1=100, t2=100.15));
  Modelica.Blocks.Sources.Step referenceStep(height=-0.3, startTime=1) "Voltage reference step, through VOTHSG"
    annotation (Placement(transformation(extent={{-28,-98},{-40,-86}})));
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
  Electrical.Controls.PSSE.ES.EXNI eXNI
    annotation (Placement(transformation(extent={{-60,-60},{-80,-40}})));
equation
  connect(gENROE.PMECH, gENROE.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,30},{-40,30},{-40,10},{-46,10}},
                                                     color={0,0,127}));
  connect(gENROE.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(eXNI.VOTHSG, referenceStep.y) annotation (Line(points={{-59,-46},{-54,-46},{-54,-92},{-40.6,-92}}, color={0,0,127}));
  connect(eXNI.ECOMP, gENROE.ETERM) annotation (Line(points={{-59,-50},{-34,-50},{-34,-6},{-46,-6}},
                                                            color={0,0,127}));
  connect(eXNI.XADIFD, gENROE.XADIFD) annotation (Line(points={{-78,-61},{-78,-68},{-42,-68},{-42,-18},{-46,-18}},
                                                          color={0,0,127}));
  connect(eXNI.EFD0, gENROE.EFD0) annotation (Line(points={{-59,-54},{-38,-54},{-38,-10},{-46,-10}},
                                                              color={0,0,127}));
  connect(eXNI.VUEL, zero.y) annotation (Line(points={{-66,-61},{-66,-80},{-40.6,-80}}, color={0,0,127}));
  connect(eXNI.VOEL, zero.y) annotation (Line(points={{-70,-61},{-70,-80},{-40.6,-80}}, color={0,0,127}));
  connect(eXNI.EFD, gENROE.EFD) annotation (Line(points={{-81,-50},{-100,-50},{-100,-10},{-92,-10}},
                                            color={0,0,127}));
  annotation (
    experiment(StopTime=10, Interval=0.001, Tolerance=1e-06),
    Documentation(info="<html>
<p>
Shows the negative current logic of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.ES.EXNI\">EXNI</a> with a crowbar
(<code>r_cr_fd = 10</code>). The voltage reference drops by 0.3 pu at 1 s, the machine loses synchronism, and the
field current is negative three times, first from 4.24 s to 4.57 s. The field voltage then follows the crowbar voltage up to
6.9 pu and returns to the regulator voltage as soon as the crowbar voltage falls below it.
</p>
<p>
Plot <code>gENROE.EFD</code>, <code>gENROE.XADIFD</code>, <code>gENROE.ETERM</code> and <code>gENROE.PELEC</code> for 10 s and compare
them with PSS/E on the same network, data and step. The base class's fault is moved beyond the end of the run.
</p>
</html>"));
end EXNINegativeCurrent;
