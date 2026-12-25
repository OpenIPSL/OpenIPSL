within OpenIPSL.Tests.Controls.PSSE.ES;
model ST5BOEL "SMIB system to test the overexcitation channel of the ST5B model"
  extends OpenIPSL.Tests.BaseClasses.SMIB;
  OpenIPSL.Electrical.Controls.PSSE.ES.ST5B sT5B(
    T_R=0,
    T_C1=0.8,
    T_B1=6,
    T_C2=0.08,
    T_B2=0.01,
    T_UC1=2,
    T_UB1=10,
    T_UC2=0,
    T_UB2=0,
    T_OC1=0.1,
    T_OB1=2,
    T_OC2=0,
    T_OB2=0,
    K_C=0.004,
    T_1=0.001,
    K_R=200,
    V_RMAX=5,
    V_RMIN=-4)
    annotation (Placement(transformation(extent={{-60,-60},{-80,-40}})));
  Modelica.Blocks.Sources.Constant PSS_off(k=0)
    annotation (Placement(transformation(extent={{-44,-44},{-52,-36}})));
  Modelica.Blocks.Sources.TimeTable VOEL(table=[0,100; 6,100; 6,0.0069; 12,0.0069; 12,100; 20,100])
    "Out of reach, below the voltage error from 6 s to 12 s, out of reach again"
    annotation (Placement(transformation(extent={{-92,-78},{-80,-66}})));
  Modelica.Blocks.Sources.Constant VUEL(k=-100)
    annotation (Placement(transformation(extent={{-92,-96},{-80,-84}})));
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
equation
  connect(PSS_off.y, sT5B.VOTHSG) annotation (Line(points={{-52.4,-40},{-56,-40},{-56,-46},{-59,-46}},
                           color={0,0,127}));
  connect(VOEL.y, sT5B.VOEL) annotation (Line(points={{-79.4,-72},{-70,-72},{-70,-61}},
                        color={0,0,127}));
  connect(VUEL.y, sT5B.VUEL) annotation (Line(points={{-79.4,-90},{-66,-90},{-66,-61}},
                        color={0,0,127}));
  connect(gENROE.ETERM, sT5B.ECOMP) annotation (Line(points={{-46,-6},{-34,-6},{-34,-50},{-59,-50}},
                                         color={0,0,127}));
  connect(sT5B.XADIFD, gENROE.XADIFD) annotation (Line(points={{-78,-61},{-78,-66},{-42,-66},{-42,-18},{-46,-18}},
                                                color={0,0,127}));
  connect(sT5B.EFD0, gENROE.EFD0) annotation (Line(points={{-59,-54},{-38,-54},{-38,-10},{-46,-10}},
                                          color={0,0,127}));
  connect(sT5B.EFD, gENROE.EFD) annotation (Line(points={{-81,-50},{-100,-50},{-100,-10},{-92,-10}},
                                            color={0,0,127}));
  connect(gENROE.PMECH, gENROE.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,30},{-40,30},{-40,10},{-46,10}},
                                                     color={0,0,127}));
  connect(gENROE.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  annotation (
experiment(StopTime=20),
    Documentation(info="<html>
<p>The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ST5B\">ST5B</a> with the overexcitation
limiter signal <code>VOEL</code> driven by a table instead of a constant, so that the exciter leaves its
voltage regulator channel.</p>
<p>The fault of the test network, from 2 s to 2.15 s, is taken by the voltage regulator channel. At 6 s
<code>VOEL</code> falls below the voltage error: the low value gate passes it, <code>sT5B.oelActive.y</code>
becomes true, and the input of the regulator gain, <code>sT5B.selectOEL.y</code>, is the output of the overexcitation channel,
<code>sT5B.oelChannel.y</code>, whose blocks use <code>T_OC1</code>, <code>T_OB1</code>,
<code>T_OC2</code> and <code>T_OB2</code>. The field voltage falls and stays below its initial value. At 12 s
<code>VOEL</code> is out of reach again, and the output steps back to the voltage regulator channel,
<code>sT5B.imLimitedLeadLag2.y</code>, which brings the terminal voltage back to its reference.</p>
<p>The second blocks of the two limiter channels have both time constants zero: they are limited
pass-throughs (<code>sT5B.imLimitedLag3</code> and <code>sT5B.imLimitedLag5</code>). In the overexcitation channel that gives the response of the test's data <code>T_OC2 = T_OB2 = 0.08</code>
s; the underexcitation channel is not selected here.</p>
</html>"));
end ST5BOEL;
