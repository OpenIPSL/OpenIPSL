within OpenIPSL.Tests.Controls.PSSE.UEL;
model MNLEX2_KF2_0
  "SMIB system to test MNLEX2 without rate feedback (K_F2 = 0)"
  extends MNLEX2(mNLEX2(K_F2=0));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.UEL.MNLEX2\">Tests.Controls.PSSE.UEL.MNLEX2</a> - a GENROU with
EXAC1 and the minimum excitation limiter MNLEX2 at <code>GEN1</code> of
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">SMIB</a>, the fault from 2.0 to 2.7 s - with the rate feedback
gain <code>K_F2 = 0</code>. The rate feedback <code>sK_F2/(1 + sT_F2)</code> of <code>VUEL</code> is then zero, and the
limiter output is the limited lag of its input alone.</p>
<p>The test exists because
<a href=\"modelica://OpenIPSL.NonElectrical.Continuous.DerivativeLag\">DerivativeLag</a>, which MNLEX2 uses for the
rate feedback, once replaced a gain of zero by one: with <code>K_F2 = 0</code> it fed back <code>s/(1 + sT_F2)</code> of
<code>VUEL</code>, and <code>VUEL</code> never reached its limit. The fix and this test are OpenIPSL pull request #564.</p>
<p>In a PSS/E 36.2 run of its twin (time steps of 0.25 and 0.125 ms) the rate feedback state stays at 0 and
<code>VUEL</code> sits at its limit <code>MEL_MAX</code> = 18 for 0.178 s after the fault. This test does the same in
Dymola, OpenModelica and System Modeler with Dassl at a tolerance of 1e-6. Against the PSS/E run at 0.25 ms, on
PSS/E's integration times and leaving out 1.995-2.03 s and 2.695-2.73 s (the fault switching),
<code>VUEL</code> differs by at most 0.19 pu, on its fall at 2.942 s where it changes by 711 pu/s (0.3 ms in time;
root mean square 8.3e-3 pu), and <code>eXAC1_1.EFD</code> by at most 5.9e-3 pu. The two PSS/E time steps differ from
each other by 0.48 pu and 2.7e-2 pu.</p>
<p>The test uses Dassl, unlike <code>MNLEX2</code>: with that test's fixed step Rkfix2 at 1 ms, Dymola holds
<code>VUEL</code> at 17.94 pu, just under the limit, for most of the 0.178 s.</p>
<p>What to plot:</p>
<ul>
<li><code>mNLEX2.VUEL</code>, against the limit <code>mNLEX2.MEL_MAX</code>: it reaches 18 shortly after the fault is
cleared and stays there for 0.178 s.</li>
<li><code>mNLEX2.derivativeLag.y</code>, the rate feedback: zero throughout.</li>
<li><code>eXAC1_1.EFD</code>, <code>gENROU.ETERM</code>, <code>gENROU.QELEC</code>.</li>
</ul>
</html>"));
end MNLEX2_KF2_0;
