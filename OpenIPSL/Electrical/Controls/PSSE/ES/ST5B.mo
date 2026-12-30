within OpenIPSL.Electrical.Controls.PSSE.ES;
model ST5B "ST5B Excitation System [IEEE2005]"
  extends OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.BaseExciter;
  parameter Types.Time T_R=0.025 "Regulator input filter time constant";
  parameter Types.Time T_C1=0.1 "Voltage regulator numerator (lead) time constant (first block)";
  parameter Types.Time T_B1=0.2 "Voltage regulator denominator (lag) time constant (first block)";
  parameter Types.Time T_C2=1 "Voltage regulator numerator (lead) time constant (second block)";
  parameter Types.Time T_B2=1 "Voltage regulator denominator (lag) time constant (second block)";
  parameter Types.PerUnit K_R=1 "Voltage regulator gain";
  parameter Types.PerUnit V_RMAX=10 "Maximum regulator output";
  parameter Types.PerUnit V_RMIN=-10 "Minimum regulator output";
  parameter Types.Time T_1=0.58 "Thyristor bridge firing control equivalent time constant";
  parameter Types.Time T_aw=1e-4 "Time constant with which the lag at the regulator output settles on its limits, at most T_1 is used (explicit solver with a fixed step longer than the default: twice the step, and a step not longer than T_1)"
    annotation (Dialog(tab="Advanced"));
  parameter Types.PerUnit K_C=0.3 "Rectifier loading factor proportional to commutating reactance";
  parameter Types.Time T_UC1=1 "UEL regulator numerator (lead) time constant (first block)";
  parameter Types.Time T_UB1=1 "UEL regulator denominator (lag) time constant (first block)";
  parameter Types.Time T_UC2=1 "UEL regulator numerator (lead) time constant (second block)";
  parameter Types.Time T_UB2=1 "UEL regulator denominator (lag) time constant (second block)";
  parameter Types.Time T_OC1=1 "OEL regulator numerator (lead) time constant (first block)";
  parameter Types.Time T_OB1=1 "OEL regulator denominator (lag) time constant (first block)";
  parameter Types.Time T_OC2=1 "OEL regulator numerator (lead) time constant (second block)";
  parameter Types.Time T_OB2=1 "OEL regulator denominator (lag) time constant (second block)";
  parameter Types.PerUnit hSelect=1e-6 "Hysteresis of the selection between the channels, in the voltage error"
    annotation (Dialog(tab="Advanced"));
  Modelica.Blocks.Math.Add VERR1 annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={-20,0})));
  NonElectrical.Logical.LV_GATE lV_Gate
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  NonElectrical.Logical.HV_GATE hV_Gate
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag(
    K=1,
    outMax=V_RMAX/K_R,
    T1=T_C1,
    T2=T_B1,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "First block of the voltage regulator channel"
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag2(
    K=1,
    outMax=V_RMAX/K_R,
    T1=T_C2,
    T2=T_B2,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "Second block of the voltage regulator channel"
    annotation (Placement(transformation(extent={{28,-10},{48,10}})));
  Modelica.Blocks.Math.Gain K_r(k=K_R) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={106,-40})));
  Modelica.Blocks.Nonlinear.Limiter limiter(uMax=V_RMAX, uMin=V_RMIN)
    annotation (Placement(transformation(extent={{114,-10},{134,10}})));
  Modelica.Blocks.Math.Add VERR2(k1=-1, k2=1) annotation (Placement(
        transformation(
        extent={{-10,10},{10,-10}},
        origin={150,0})));
  Modelica.Blocks.Math.Gain K_c(k=K_C) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={136,-92})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag1(
    K=1,
    T1=T_UC1,
    T2=T_UB1,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R,
    outMax=V_RMAX/K_R) "First block of the underexcitation channel"
    annotation (Placement(transformation(extent={{0,-60},{20,-40}})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag3(
    K=1,
    outMax=V_RMAX/K_R,
    T1=if T_UC2 >= C.eps and T_UB2 >= C.eps then T_UC2 else 1,
    T2=if T_UC2 >= C.eps and T_UB2 >= C.eps then T_UB2 else 1,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "Second block of the underexcitation channel when it has a lead and a lag time constant"
    annotation (Placement(transformation(extent={{28,-60},{48,-40}})));
  NonElectrical.Continuous.SimpleLagLim imLimitedLag3(
    K=1,
    T=T_UB2,
    outMax=V_RMAX/K_R,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "Second block of the underexcitation channel when T_UC2 or T_UB2 is zero: a limited first-order lag, or with a zero T_UB2 a limited pass-through"
    annotation (Placement(transformation(extent={{28,-90},{48,-70}})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag4(
    K=1,
    outMax=V_RMAX/K_R,
    T1=T_OC1,
    T2=T_OB1,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "First block of the overexcitation channel"
    annotation (Placement(transformation(extent={{0,-140},{20,-120}})));
  NonElectrical.Continuous.LeadLagLim imLimitedLeadLag5(
    K=1,
    outMax=V_RMAX/K_R,
    T1=if T_OC2 >= C.eps and T_OB2 >= C.eps then T_OC2 else 1,
    T2=if T_OC2 >= C.eps and T_OB2 >= C.eps then T_OB2 else 1,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "Second block of the overexcitation channel when it has a lead and a lag time constant"
    annotation (Placement(transformation(extent={{28,-140},{48,-120}})));
  NonElectrical.Continuous.SimpleLagLim imLimitedLag5(
    K=1,
    T=T_OB2,
    outMax=V_RMAX/K_R,
    outMin=V_RMIN/K_R,
    y_start=VR0/K_R) "Second block of the overexcitation channel when T_OC2 or T_OB2 is zero: a limited first-order lag, or with a zero T_OB2 a limited pass-through"
    annotation (Placement(transformation(extent={{28,-170},{48,-150}})));
  Modelica.Blocks.Math.Add uelChannel(
    k1=if T_UC2 >= C.eps and T_UB2 >= C.eps then 1 else 0,
    k2=if T_UC2 >= C.eps and T_UB2 >= C.eps then 0 else 1)
    "Output of the underexcitation channel: the lead-lag second block, or the lag one when T_UC2 or T_UB2 is zero"
    annotation (Placement(transformation(extent={{54,-56},{64,-44}})));
  Modelica.Blocks.Math.Add oelChannel(
    k1=if T_OC2 >= C.eps and T_OB2 >= C.eps then 1 else 0,
    k2=if T_OC2 >= C.eps and T_OB2 >= C.eps then 0 else 1)
    "Output of the overexcitation channel: the lead-lag second block, or the lag one when T_OC2 or T_OB2 is zero"
    annotation (Placement(transformation(extent={{54,-136},{64,-124}})));
  Modelica.Blocks.Sources.RealExpression uelMargin(y=VUEL - DiffV.y)
    "VUEL, the underexcitation limiter signal, less the voltage error: the two inputs of the high value gate"
    annotation (Placement(transformation(extent={{2,-31},{30,-19}})));
  Modelica.Blocks.Logical.Hysteresis uelActive(
    uLow=-hSelect,
    uHigh=hSelect,
    pre_y_start=false) "True while the high value gate passes VUEL"
    annotation (Placement(transformation(extent={{36,-31},{48,-19}})));
  Modelica.Blocks.Logical.Switch selectUEL
    "The underexcitation channel while VUEL is active, otherwise the voltage regulator channel"
    annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        origin={78,-25})));
  Modelica.Blocks.Sources.RealExpression oelMargin(y=hV_Gate.y - VOEL)
    "The output of the high value gate less VOEL, the overexcitation limiter signal: the two inputs of the low value gate"
    annotation (Placement(transformation(extent={{28,-106},{56,-94}})));
  Modelica.Blocks.Logical.Hysteresis oelActive(
    uLow=-hSelect,
    uHigh=hSelect,
    pre_y_start=false) "True while the low value gate passes VOEL"
    annotation (Placement(transformation(extent={{62,-106},{74,-94}})));
  Modelica.Blocks.Logical.Switch selectOEL
    "The overexcitation channel while VOEL is active, otherwise the channel selected before it"
    annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        origin={92,-100})));
  NonElectrical.Continuous.SimpleLagLimVar simpleLagLimVar(
    K=1,
    T_aw=T_aw,
    T=T_1,
    y_start=Efd0)
    annotation (Placement(transformation(extent={{174,-10},{194,10}})));
  Modelica.Blocks.Math.Gain high(k=V_RMAX) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={150,62})));
  Modelica.Blocks.Math.Gain low(k=V_RMIN) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={150,26})));
  NonElectrical.Continuous.SimpleLag TransducerDelay(
    K=1,
    T=T_R,
    y_start=ECOMP0) annotation (Placement(transformation(extent={{-170,-10},{-150,10}})));
protected
  parameter Types.PerUnit VR0(fixed=false);
initial equation
  VR0 = Efd0 + K_C*XADIFD;
  V_REF = VR0/K_R + ECOMP;
equation
  connect(VERR1.y, imLimitedLeadLag.u) annotation (Line(points={{-9,0},{-2,0}}, color={0,0,127}));
  connect(imLimitedLeadLag.y, imLimitedLeadLag2.u) annotation (Line(points={{21,0},{26,0}}, color={0,0,127}));
  connect(imLimitedLeadLag1.u, imLimitedLeadLag.u) annotation (Line(points={{-2,-50},{-4,-50},{-4,0},{-2,0}}, color={0,0,127}));
  connect(imLimitedLeadLag1.y, imLimitedLeadLag3.u) annotation (Line(points={{21,-50},{26,-50}}, color={0,0,127}));
  connect(imLimitedLeadLag1.y, imLimitedLag3.u) annotation (Line(points={{21,-50},{24,-50},{24,-80},{26,-80}}, color={0,0,127}));
  connect(imLimitedLeadLag4.u, imLimitedLeadLag.u) annotation (Line(points={{-2,-130},{-4,-130},{-4,0},{-2,0}}, color={0,0,127}));
  connect(imLimitedLeadLag4.y, imLimitedLeadLag5.u) annotation (Line(points={{21,-130},{26,-130}}, color={0,0,127}));
  connect(imLimitedLeadLag4.y, imLimitedLag5.u) annotation (Line(points={{21,-130},{24,-130},{24,-160},{26,-160}}, color={0,0,127}));
  connect(imLimitedLeadLag2.y, selectUEL.u3) annotation (Line(points={{49,0},{52,0},{52,-17},{66,-17}}, color={0,0,127}));
  connect(imLimitedLeadLag3.y, uelChannel.u1) annotation (Line(points={{49,-50},{51,-50},{51,-46.4},{53,-46.4}}, color={0,0,127}));
  connect(imLimitedLag3.y, uelChannel.u2) annotation (Line(points={{49,-80},{52,-80},{52,-53.6},{53,-53.6}}, color={0,0,127}));
  connect(uelChannel.y, selectUEL.u1) annotation (Line(points={{64.5,-50},{65,-50},{65,-33},{66,-33}}, color={0,0,127}));
  connect(uelMargin.y, uelActive.u) annotation (Line(points={{31.4,-25},{34.8,-25}}, color={0,0,127}));
  connect(uelActive.y, selectUEL.u2) annotation (Line(points={{48.6,-25},{66,-25}}, color={255,0,255}));
  connect(selectUEL.y, selectOEL.u3) annotation (Line(points={{89,-25},{90,-25},{90,-60},{78,-60},{78,-92},{80,-92}}, color={0,0,127}));
  connect(imLimitedLeadLag5.y, oelChannel.u1) annotation (Line(points={{49,-130},{51,-130},{51,-126.4},{53,-126.4}}, color={0,0,127}));
  connect(imLimitedLag5.y, oelChannel.u2) annotation (Line(points={{49,-160},{52,-160},{52,-133.6},{53,-133.6}}, color={0,0,127}));
  connect(oelChannel.y, selectOEL.u1) annotation (Line(points={{64.5,-130},{78,-130},{78,-108},{80,-108}}, color={0,0,127}));
  connect(oelMargin.y, oelActive.u) annotation (Line(points={{57.4,-100},{60.8,-100}}, color={0,0,127}));
  connect(oelActive.y, selectOEL.u2) annotation (Line(points={{74.6,-100},{80,-100}}, color={255,0,255}));
  connect(selectOEL.y, K_r.u) annotation (Line(points={{103,-100},{106,-100},{106,-52}}, color={0,0,127}));
  connect(K_r.y, limiter.u) annotation (Line(points={{106,-29},{106,0},{112,0}}, color={0,0,127}));
  connect(limiter.y, VERR2.u2) annotation (Line(points={{135,0},{136,0},{136,6},{138,6}}, color={0,0,127}));
  connect(K_c.y, VERR2.u1) annotation (Line(points={{136,-81},{136,-6},{138,-6}}, color={0,0,127}));
  connect(XADIFD, K_c.u) annotation (Line(points={{80,-200},{80,-180},{136,-180},{136,-104}}, color={0,0,127}));
  connect(VERR2.y, simpleLagLimVar.u) annotation (Line(points={{161,0},{172,0}}, color={0,0,127}));
  connect(simpleLagLimVar.y, EFD) annotation (Line(points={{195,0},{210,0}}, color={0,0,127}));
  connect(high.y, simpleLagLimVar.outMax) annotation (Line(points={{161,62},{192,62},{192,14}}, color={0,0,127}));
  connect(low.y, simpleLagLimVar.outMin) annotation (Line(points={{161,26},{168,26},{168,-24},{176,-24},{176,-14}}, color={0,0,127}));
  connect(high.u, TransducerDelay.u) annotation (Line(points={{138,62},{130,62},{130,120},{-178,120},{-178,0},{-172,0}}, color={0,0,127}));
  connect(low.u, TransducerDelay.u) annotation (Line(points={{138,26},{130,26},{130,120},{-178,120},{-178,0},{-172,0}}, color={0,0,127}));
  connect(ECOMP, TransducerDelay.u) annotation (Line(points={{-200,0},{-172,0}}, color={0,0,127}));
  connect(TransducerDelay.y, DiffV.u2) annotation (Line(points={{-149,0},{-132,0},{-132,-6},{-122,-6}}, color={0,0,127}));
  connect(DiffV.y, hV_Gate.u1) annotation (Line(points={{-99,0},{-96,0},{-96,6},{-92,6}}, color={0,0,127}));
  connect(hV_Gate.u2, VUEL) annotation (Line(points={{-92,-6},{-96,-6},{-96,-100},{-130,-100},{-130,-200}}, color={0,0,127}));
  connect(hV_Gate.y, lV_Gate.u1) annotation (Line(points={{-69,0},{-66,0},{-66,6},{-62,6}}, color={0,0,127}));
  connect(lV_Gate.u2, VOEL) annotation (Line(points={{-62,-6},{-66,-6},{-66,-100},{-70,-100},{-70,-200}}, color={0,0,127}));
  connect(lV_Gate.y, VERR1.u2) annotation (Line(points={{-39,0},{-36,0},{-36,-6},{-32,-6}}, color={0,0,127}));
  connect(VOTHSG, VERR1.u1) annotation (Line(points={{-200,90},{-36,90},{-36,6},{-32,6}}, color={0,0,127}));
  annotation (
    Diagram(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-200,-200},{200,160}},
        grid={2,2})),
    Icon(coordinateSystem(
        extent={{-100,-100},{100,100}},
        preserveAspectRatio=true,
        grid={2,2}), graphics={Text(
          extent={{-100,160},{100,100}},
          textColor={28,108,200},
          textString="ST5B")}),
    Documentation(info="<html>
<p>Static excitation system of type ST5B of [IEEE2005].</p>
<p>The voltage error passes a high value gate with the underexcitation limiter signal <code>VUEL</code>
and then a low value gate with the overexcitation limiter signal <code>VOEL</code>. The result, with the
stabilizer signal <code>VOTHSG</code> added, is the input of three channels of two limited lead-lag blocks each:</p>
<ul>
<li>the voltage regulator channel, with <code>T_C1</code>, <code>T_B1</code>, <code>T_C2</code> and <code>T_B2</code>;</li>
<li>the underexcitation channel, with <code>T_UC1</code>, <code>T_UB1</code>, <code>T_UC2</code> and <code>T_UB2</code>;</li>
<li>the overexcitation channel, with <code>T_OC1</code>, <code>T_OB1</code>, <code>T_OC2</code> and <code>T_OB2</code>.</li>
</ul>
<p>The second block of a limiter channel without a lead time constant (<code>T_UC2</code> or <code>T_OC2</code>
zero) is a limited first-order lag. With a zero lag time constant (<code>T_UB2</code> or <code>T_OB2</code>) it
passes its input on, limited, whatever its lead time constant, as PSS/E 36.2.1 does: data that leave that block
out keep working.</p>
<p>The regulator gain <code>K_R</code> takes the output of the channel that belongs to the signal the gates pass:</p>
<ul>
<li>the overexcitation channel while <code>VOEL</code> is below the output of the high value gate (<code>oelActive.y</code>);</li>
<li>otherwise the underexcitation channel while <code>VUEL</code> is above the voltage error (<code>uelActive.y</code>);</li>
<li>otherwise the voltage regulator channel.</li>
</ul>
<p>All three channels follow their common input at all times. In steady state their outputs are equal, and a
change of the selected channel then leaves the output where it is; during a transient the output steps to the
value of the channel that takes over.</p>
<p>The two conditions have a hysteresis: a limiter channel is selected once its signal has passed the other
input of its gate by <code>hSelect</code>, and is left once it has fallen back by <code>hSelect</code> on the
other side. Without it, a voltage error that stays at a limiter signal while the outputs of the two channels
differ can make the selection chatter: in a 20 s test Dymola recorded 63,403 changes of the underexcitation
selection, and System Modeler had written 208,000 rows by 6.37 s. With it the selection then alternates at a finite rate while the voltage error stays near the
limiter signal. Within <code>hSelect</code> of a takeover the gates can already pass one limiter signal while
the selection still holds the other channel. <code>hSelect</code> has to be greater than zero.</p>
<p>When no limiter is used, <code>VUEL</code> is connected to a large negative constant and <code>VOEL</code>
to a large positive one, and the voltage regulator channel stays selected. The initialization assumes that
the voltage regulator channel is selected.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td>PSS&reg;E Manual</td>
</tr>
<tr>
<td><p>Last update</p></td>
<td>2016-04-29</td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/tinrabuzin\">@tinrabuzin</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"));
end ST5B;
