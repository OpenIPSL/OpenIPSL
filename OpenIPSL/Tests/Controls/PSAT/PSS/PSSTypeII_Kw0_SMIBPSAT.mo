within OpenIPSL.Tests.Controls.PSAT.PSS;
model PSSTypeII_Kw0_SMIBPSAT
  "PSSTypeII_SMIBPSAT with the stabilizer gain Kw = 0, the library twin of the PSAT 2.1.11 unit test ut_pss_type2_kw0"
  extends PSSTypeII_SMIBPSAT(pss(Kw=0));
  annotation (experiment(StopTime=10, Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSAT.PSS.PSSTypeII_SMIBPSAT\">PSSTypeII_SMIBPSAT</a> with the
stabilizer gain <code>Kw</code> set to zero, the wash-out time constant <code>Tw</code> unchanged. The stabilizer
output <code>pss.vs</code> must then stay at zero throughout, and the machine, the AVR and the network must follow
the same disturbances as without a stabilizer.</p>
<p>What to plot: <code>pss.vs</code>, which is zero from start to end, the rotor speed <code>machine.w</code> and the
field voltage <code>machine.vf</code>, against <code>PSSTypeII_SMIBPSAT</code>.</p>
<h4>Why this test exists</h4>
<p>It is the library twin of the PSAT 2.1.11 unit test <code>ut_pss_type2_kw0</code>. Until the fix of
<code>NonElectrical.Continuous.DerivativeLag</code> that added this test (OpenIPSL pull request #564), a gain of zero in that block was replaced
by one: with <code>Kw = 0</code> the washout became <code>s/(1 + sTw)</code> instead of zero, and its output went on
through the two lead-lag stages and the limiter, so this test gave a stabilizer output where PSAT gives none.</p>
</html>"));
end PSSTypeII_Kw0_SMIBPSAT;
