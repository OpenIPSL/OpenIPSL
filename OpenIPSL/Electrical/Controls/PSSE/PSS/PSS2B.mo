within OpenIPSL.Electrical.Controls.PSSE.PSS;
model PSS2B "PSS2B - Dual-Input Stabilizer Model [IEEE2005]"
  extends Icons.VerifiedModel;
  extends BaseClasses.BasePSS;
  parameter Real T_w1=10 "Washout time constant 1";
  parameter Real T_w2=10 "Washout time constant 2";
  parameter Real T_6=1e-9 "Lag time constant 6";
  parameter Real T_w3=10 "Washout time constant 3";
  parameter Real T_w4=1e-9 "Washout time constant 4";
  parameter Real T_7=10 "Lag time constant 7";
  parameter Real K_S2=0.99 "Lag gain 2, T_7/H";
  parameter Real K_S3=1 "Lag gain 3";
  parameter Real T_8=0.5 "Ramp-tracking filter time constant";
  parameter Real T_9=0.1 "Ramp-tracking filter time constant";
  parameter Real K_S1=20 "PSS gain";
  parameter Real T_1=0.15 "Lead-lag time constant 1";
  parameter Real T_2=0.025 "Lead-lag time constant 2";
  parameter Real T_3=0.15 "Lead-lag time constant 3";
  parameter Real T_4=0.025 "Lead-lag time constant 4";
  parameter Real T_10=1e-9 "Lead-lag time constant 10";
  parameter Real T_11=0.033 "Lead-lag time constant 11";
  parameter Real V_S1MAX=0.08 "PSS input 1 max. limit";
  parameter Real V_S1MIN=-0.08 "PSS input 1 min. limit";
  parameter Real V_S2MAX=1.25 "PSS input 2 max. limit";
  parameter Real V_S2MIN=-1.25 "PSS input 2 min. limit";
  parameter Real V_STMAX=0.1 "PSS output max. limit, 0.1 ~ 0.2";
  parameter Real V_STMIN=-0.1 "PSS output min. limit, -0.05 ~ -0.1";
  parameter Integer M = 5 "Ramp tracking filter coefficient";
  parameter Integer N = 1 "Ramp tracking filter coefficient";
  OpenIPSL.NonElectrical.Continuous.LeadLag Leadlag1(
    K=1,
    T1=T_1,
    T2=T_2,
    y_start=0) annotation (Placement(transformation(extent={{72,-10},{92,10}})));
  OpenIPSL.NonElectrical.Continuous.LeadLag Leadlag2(
    K=1,
    T1=T_3,
    T2=T_4,
    y_start=0) annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLag SimpleLag1(
    K=1,
    T=T_6,
    y_start=0) annotation (Placement(transformation(extent={{-84,10},{-64,30}})));
  OpenIPSL.NonElectrical.Continuous.SimpleLag SimpleLag2(
    K=K_S2,
    T=T_7,
    y_start=0) annotation (Placement(transformation(extent={{-84,-30},{-64,-10}})));
  OpenIPSL.NonElectrical.Continuous.LeadLag Leadlag3(
    K=1,
    T1=T_10,
    T2=T_11,
    y_start=0) annotation (Placement(transformation(extent={{130,-10},{150,10}})));
  Modelica.Blocks.Nonlinear.Limiter limiter(uMax=V_STMAX, uMin=V_STMIN) annotation (Placement(transformation(extent={{160,-10},{180,10}})));
  Modelica.Blocks.Nonlinear.Limiter limiter1(uMax=V_S1MAX, uMin=V_S1MIN) annotation (Placement(transformation(extent={{-180,10},{-160,30}})));
  Modelica.Blocks.Nonlinear.Limiter limiter2(uMax=V_S2MAX, uMin=V_S2MIN) annotation (Placement(transformation(extent={{-180,-30},{-160,-10}})));
  Modelica.Blocks.Math.Add add(k2=+K_S3) annotation (Placement(transformation(extent={{-52,4},{-32,24}})));
  Modelica.Blocks.Math.Add add1(k2=-1) annotation (Placement(transformation(extent={{14,-10},{34,10}})));
  Modelica.Blocks.Math.Gain gain(k=K_S1) annotation (Placement(transformation(extent={{42,-10},{62,10}})));
  NonElectrical.Continuous.DerivativeLag derivativeLag(
    K=T_w1,
    T=T_w1,
    y_start=0,
    x_start=V_S10) annotation (Placement(transformation(extent={{-148,10},{-128,30}})));
  NonElectrical.Continuous.DerivativeLag derivativeLag1(
    y_start=0,
    K=T_w2,
    T=T_w2) annotation (Placement(transformation(extent={{-116,10},{-96,30}})));
  NonElectrical.Continuous.DerivativeLag derivativeLag2(
    y_start=0,
    K=T_w3,
    T=T_w3,
    x_start=V_S20) annotation (Placement(transformation(extent={{-148,-30},{-128,-10}})));
  NonElectrical.Continuous.DerivativeLag derivativeLag3(
    y_start=0,
    K=T_w4,
    T=T_w4) annotation (Placement(transformation(extent={{-116,-30},{-96,-10}})));
  NonElectrical.Continuous.RampTrackingFilter rampTrackingFilter(
    M=M,
    N=N,
    T_1=T_8,
    T_2=T_9) annotation (Placement(transformation(extent={{-22,4},{-2,24}})));
protected
  parameter Real V_S10(fixed=false);
  parameter Real V_S20(fixed=false);
initial equation
  V_S10 = V_S1;
  V_S20 = V_S2;

equation
  connect(Leadlag3.y, limiter.u) annotation (Line(points={{151,0},{158,0}}, color={0,0,127}));
  connect(Leadlag2.y, Leadlag3.u) annotation (Line(points={{121,0},{128,0}}, color={0,0,127}));
  connect(Leadlag2.u, Leadlag1.y) annotation (Line(points={{98,0},{93,0}}, color={0,0,127}));
  connect(SimpleLag1.y, add.u1) annotation (Line(points={{-63,20},{-54,20}}, color={0,0,127}));
  connect(SimpleLag2.y, add.u2) annotation (Line(points={{-63,-20},{-60,-20},{-60,8},{-54,8}}, color={0,0,127}));
  connect(add1.y, gain.u) annotation (Line(points={{35,0},{40,0}}, color={0,0,127}));
  connect(gain.y, Leadlag1.u) annotation (Line(points={{63,0},{70,0}}, color={0,0,127}));
  connect(derivativeLag.y, derivativeLag1.u) annotation (Line(points={{-127,20},{-118,20}}, color={0,0,127}));
  connect(derivativeLag3.u, derivativeLag2.y) annotation (Line(points={{-118,-20},{-127,-20}}, color={0,0,127}));
  connect(derivativeLag1.y, SimpleLag1.u) annotation (Line(points={{-95,20},{-86,20}}, color={0,0,127}));
  connect(derivativeLag3.y, SimpleLag2.u) annotation (Line(points={{-95,-20},{-86,-20}}, color={0,0,127}));
  connect(derivativeLag2.u, limiter2.y) annotation (Line(points={{-150,-20},{-159,-20}}, color={0,0,127}));
  connect(derivativeLag.u, limiter1.y) annotation (Line(points={{-150,20},{-159,20}}, color={0,0,127}));
  connect(add.y, rampTrackingFilter.u) annotation (Line(points={{-31,14},{-24,14}},color={0,0,127}));
  connect(rampTrackingFilter.y, add1.u1) annotation (Line(points={{-1,14},{4,14},{4,6},{12,6}}, color={0,0,127}));
  connect(add1.u2, add.u2) annotation (Line(points={{12,-6},{4,-6},{4,-20},{-60,-20},{-60,8},{-54,8}}, color={0,0,127}));
  connect(V_S1, limiter1.u)
    annotation (Line(points={{-220,40},{-190,40},{-190,20},{-182,20}},
                                                             color={0,0,127}));
  connect(V_S2, limiter2.u) annotation (Line(points={{-220,-40},{-190,-40},{-190,-20},{-182,-20}},
                      color={0,0,127}));
  connect(limiter.y, VOTHSG) annotation (Line(points={{181,0},{210,0}}, color={0,0,127}));
  annotation (Icon(graphics={Text(
          extent={{-40,80},{40,40}},
          textColor={28,108,200},
          textString="PSS2B")}),
          Documentation(info="<html>
<p>IEEE Dual-Input Stabilizer Model.</p>
<p>The ramp-tracking filter, [(1 + s&middot;T_8) / (1 + s&middot;T_9)<sup>M</sup>]<sup>N</sup>, is <a href=\"modelica://OpenIPSL.NonElectrical.Continuous.RampTrackingFilter\"><code>OpenIPSL.NonElectrical.Continuous.RampTrackingFilter</code></a>; its Documentation says how it was verified against PSS/E.</p>
<h4>Ramp-tracking filter: order M&middot;N</h4>
<p>The filter has a denominator of order M&middot;N, as in IEEE Std 421.5. PSS/E uses the same transfer function: PSS/E 36.2.1 moves M&middot;N of the eight states of its filter, and its output matches order M&middot;N, as does the PSS/E v.33 output used in <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a>. For this block the standard and PSS/E agree.</p>
<p>In OpenIPSL 3.1.0 the filter had order M + N: six lags instead of five for the common M = 5, N = 1. The two orders agree only for M = N = 2 and for the bypass (M = 0 or N = 0). This was pointed out in <a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>. From OpenIPSL 2.0.0 to 3.0.1 the filter had order M + N - 1 (N + 1 for M = 1), which is M&middot;N only for N = 1 and M &gt; 1; the update of 2024, as in [Laera2022], connected the M-th lag and gave the order M + N. With any other M and N, results of models that use this stabilizer differ from those of OpenIPSL 3.1.0.</p>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B</code></a> uses M = 0 and N = 0, which bypasses the filter, so this test does not exercise it. With the filter in use, the test was compared with PSS/E 36.2.1 for (M, N) = (5, 1), (2, 2) and (2, 4), with T_8 = 0.5 s and T_9 = 0.1 s: PSS/E moves M&middot;N states of its filter, and the root mean square error of the stabilizer&apos;s output VOTHSG is 1.6e-4 pu with order M&middot;N against 7.7e-3 pu with order M + N for (5, 1), and 5.5e-4 pu against 7.8e-2 pu for (2, 4); for (2, 2), where the two orders agree, it is 2.1e-4 pu. The filter is the same block as in <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.PSS.PSS2A\"><code>PSS2A</code></a>, verified through that model and its test, <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A</code></a>, as well.</p>
<p>The figure shows the stabilizer&apos;s output in that test with M = 5, N = 1, T_8 = 0.5 s and T_9 = 0.1 s, after a fault at 2 s: PSS/E 36.2.1 (solid), this model with the filter of order M&middot;N and with the order M + N of OpenIPSL 3.1.0 (dashed), and below the absolute error of each against PSS/E.</p>
<p><img src=\"modelica://OpenIPSL/Resources/images/RampTrackingFilter/PSS2B_VOTHSG.png\" alt=\"PSS2B output VOTHSG against PSS/E 36.2.1, filter of order M*N and of order M + N\"/></p>
</html>",
  revisions="<html><table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Manual</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-23</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p>Luigi Vanfretti <a href=\"https://github.com/lvanfretti\">@lvanfretti</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
<p>Revisions:</p>
<ul>
<li>2026-12-23: the ramp-tracking filter has order M&middot;N, as in IEEE Std 421.5 and PSS/E (<a href=\"https://github.com/OpenIPSL/OpenIPSL/issues/372\">issue #372</a>); verified against PSS/E 36.2.1 with the filter in use; Documentation of the change, with a figure.</li>
<li>2025-10-22: Documentation of the ramp-tracking filter&apos;s implementation (<a href=\"https://github.com/OpenIPSL/OpenIPSL/pull/374\">#374</a>).</li>
<li>2020-04-25: <a href=\"modelica://OpenIPSL.NonElectrical.Continuous.RampTrackingFilter\"><code>RampTrackingFilter</code></a> reimplemented with the M-th lag left unconnected: order M + N - 1 (N + 1 for M = 1), which is M&middot;N for N = 1 and M &gt; 1 (OpenIPSL 2.0.0 to 3.0.1); on 2024-08-15 that lag was connected, order M + N (OpenIPSL 3.1.0), as in <a href=\"modelica://OpenIPSL.UsersGuide.References\">[Laera2022]</a>.</li>
<li>Earlier versions: Le Qi, KTH Royal Institute of Technology; <a href=\"https://github.com/GiuseppeLaera\">@GiuseppeLaera</a>.</li>
</ul>
</html>"),
    Diagram(coordinateSystem(extent={{-200,-80},{200,80}})));
end PSS2B;
