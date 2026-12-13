within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DUPade "SMIB system to test GGOV1DU with the Pade delay option and no transport lag (Teng = 0)"
  extends GGOV1DU(gGOV1DU(delay=OpenIPSL.Types.DelayType.PadeDelay));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with the parameter <code>delay</code>
of the governor set to \"Pade Delay\".
Its transport lag is <code>Teng = 0</code>, so no Pade approximation is used and the signal passes through without delay.
</p>
<p>
Simulate this test and <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> for 10 seconds each, and plot the same variable of both in one diagram:
<code>gENROU.SPEED</code>, <code>gENROU.delta</code> and <code>gGOV1DU.PMECH</code>. What to expect: the curves of the two tests
coincide, because without a transport lag the choice of <code>delay</code> has no effect. To see the effect of the approximation, compare
the tests <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1Pade\">GGOV1Pade</a> and <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a>, where <code>Teng</code> is 0.5 s.
</p>
</html>"));
end GGOV1DUPade;
