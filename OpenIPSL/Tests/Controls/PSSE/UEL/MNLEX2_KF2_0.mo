within OpenIPSL.Tests.Controls.PSSE.UEL;
model MNLEX2_KF2_0
  "SMIB system to test MNLEX2 without rate feedback (K_F2 = 0)"
  extends MNLEX2(mNLEX2(K_F2=0));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_fixedstepsize=0.001,
      __Dymola_Algorithm="Rkfix2"),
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
Dymola and OpenModelica. Outside the instants of the fault switching, <code>VUEL</code> is within 8.7e-3 pu of PSS/E at
PSS/E's own time points, and <code>eXAC1_1.EFD</code> within 8.9e-3 pu, less than the 1.4e-2 pu by which the two PSS/E
time steps differ.</p>
<p>What to plot:</p>
<ul>
<li><code>mNLEX2.VUEL</code>, against the limit <code>mNLEX2.MEL_MAX</code>: it reaches 18 shortly after the fault is
cleared and stays there for 0.178 s.</li>
<li><code>mNLEX2.derivativeLag.y</code>, the rate feedback: zero throughout.</li>
<li><code>eXAC1_1.EFD</code>, <code>gENROU.ETERM</code>, <code>gENROU.QELEC</code>.</li>
</ul>
</html>"));
end MNLEX2_KF2_0;
