within OpenIPSL.Tests.Controls.PSSE.PSS;
model STABNI "SMIB system to test functionality of STABNI model"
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
    v_0=1) annotation (Placement(transformation(extent={{-88,20},{-48,60}})));
  Modelica.Blocks.Sources.Constant zero(k=0) annotation (Placement(transformation(extent={{-24,-84},{-36,-72}})));
  OpenIPSL.Electrical.Controls.PSSE.ES.ESST1A eSST1A(
    V_IMAX=0.3,
    V_IMIN=-0.3,
    T_C=2,
    T_B=10,
    T_C1=0.08,
    T_B1=0.083,
    K_A=300,
    V_AMAX=7,
    V_AMIN=-7,
    V_RMAX=5.2,
    V_RMIN=-5.2,
    K_C=0.38,
    K_F=1,
    T_F=1,
    K_LR=1,
    I_LR=0,
    T_A=0.1,
    T_R=0.1)
    annotation (Placement(transformation(extent={{-56,-68},{-86,-38}})));
  Modelica.Blocks.Sources.Constant minusInf(k=-Modelica.Constants.inf) annotation (Placement(transformation(extent={{-96,-96},{-84,-84}})));
  Modelica.Blocks.Sources.Constant plusInf(k=Modelica.Constants.inf) annotation (Placement(transformation(extent={{-46,-96},{-58,-84}})));
  OpenIPSL.Electrical.Controls.PSSE.PSS.STABNI sTABNI(
    K=1,
    T_1=1,
    T_2=0.05,
    T_0=0.5,
    LIMIT=0.05)
    annotation (Placement(transformation(extent={{-80,-20},{-60,0}})));
equation
  connect(gENROE.PMECH, gENROE.PMECH0) annotation (Line(points={{-92,50},{-98,50},{-98,68},{-40,68},{-40,50},{-46,50}},
                                                     color={0,0,127}));
  connect(eSST1A.ECOMP, gENROE.ETERM) annotation (Line(points={{-54.5,-53},{-38,-53},{-38,34},{-46,34}},
                                            color={0,0,127}));
  connect(minusInf.y, eSST1A.VUEL2) annotation (Line(points={{-83.4,-90},{-75.515,-90},{-75.515,-69.485}}, color={0,0,127}));
  connect(eSST1A.VUEL, zero.y) annotation (Line(points={{-65,-69.5},{-65,-78},{-36.6,-78}}, color={0,0,127}));
  connect(eSST1A.VUEL3, eSST1A.VUEL2) annotation (Line(points={{-78.7775,-69.4925},{-78.7775,-90},{-75.515,-90},{-75.515,-69.485}},
                                                              color={0,0,127}));
  connect(plusInf.y, eSST1A.VOEL) annotation (Line(points={{-58.6,-90},{-71,-90},{-71,-69.5}}, color={0,0,127}));
  connect(eSST1A.EFD, gENROE.EFD) annotation (Line(points={{-87.5,-53},{-98,-53},{-98,30},{-92,30}},
                                            color={0,0,127}));
  connect(eSST1A.VT, gENROE.ETERM) annotation (Line(points={{-54.5375,-64.7375},{-38,-64.7375},{-38,34},{-46,34}},
                                             color={0,0,127}));
  connect(eSST1A.EFD0, gENROE.EFD0) annotation (Line(points={{-54.5,-59},{-40,-59},{-40,30},{-46,30}},
                                          color={0,0,127}));
  connect(sTABNI.PELEC, gENROE.PELEC) annotation (Line(points={{-82,-10},{-100,-10},{-100,72},{-36,72},{-36,46},{-46,46}},
                                                      color={0,0,127}));
  connect(eSST1A.VOTHSG2, zero.y) annotation (Line(points={{-54.5,-41},{-50,-41},{-50,-78},{-36.6,-78}}, color={0,0,127}));
  connect(sTABNI.VOTHSG, eSST1A.VOTHSG) annotation (Line(points={{-59,-10},{-46,-10},{-46,-47},{-54.5,-47}},
                                                    color={0,0,127}));
  connect(gENROE.p, GEN1.p)
    annotation (Line(points={{-48,40},{-34,40},{-34,0},{-30,0}},
                                                       color={0,0,255}));
  connect(gENROE.XADIFD, eSST1A.XADIFD) annotation (Line(points={{-46,22},{-42,22},{-42,-76},{-83,-76},{-83,-69.5}}, color={0,0,127}));
  annotation (
experiment(StopTime=10),
    Documentation(info="<html>
<p>The stabilizer <code>Electrical.Controls.PSSE.PSS.STABNI</code> on the <code>GENROE</code> and <code>ESST1A</code>
of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.IEEEST\">Tests.Controls.PSSE.PSS.IEEEST</a>, on
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">SMIB</a>, the network of the library's PSS/E tests. Its
output enters the exciter's voltage error (<code>VOTHSG</code>). The fault of <code>SMIB</code> at bus
<code>FAULT</code> from 2 s to 2.15 s drives the stabilizer to both limits (<code>LIMIT = 0.05</code> pu) for about
1 s in all, so that the washouts, the lead-lag and the limit without windup are all exercised.</p>
<p><code>T_2</code> has no effect, as in PSS/E 36.2.1: with the limit out of reach (<code>LIMIT = 10</code> pu)
PSS/E gives the same <code>VOTHSG</code> to the last digit for <code>T_2 = 0.05</code> s and 0.2 s, and the model does
not use it.</p>
<p>Simulate it for 10 s and plot <code>sTABNI.VOTHSG</code> against the stabilizer output <code>VOTHSG</code> of the
machine at bus <code>GEN1</code> in PSS/E, and <code>gENROE.SPEED</code> against its <code>SPEED</code>.</p>
<h4>Why this test exists</h4>
<p>Until OpenIPSL/OpenIPSL#245 named it, no example or test used <code>STABNI</code>. With the same data, PSS/E
36.2.1 and this test give the stabilizer output <code>VOTHSG</code> within 1e-5 pu (rms over 10 s) when PSS/E
applies and clears the fault at exactly 2 s and 2.15 s. At a time step of 0.25 ms, PSS/E can apply an event one
step later than requested, which alone changes <code>VOTHSG</code> by about 5e-5 pu.</p>
</html>"));
end STABNI;
