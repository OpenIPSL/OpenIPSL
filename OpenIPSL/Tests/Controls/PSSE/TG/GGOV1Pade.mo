within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1Pade "SMIB system to test GGOV1 with the Pade approximation of the transport lag Teng"
  extends GGOV1(gGOV1(delay=OpenIPSL.Types.DelayType.PadeDelay));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with the parameter <code>delay</code>
of the governor set to \"Pade Delay\": the transport lag <code>Teng = 0.5</code> s is approximated by a second order
Pade approximation, which can be linearised.
Simulate for 10 seconds and compare with the test GGOV1, which uses the fixed delay.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1.PMECH</code></li>
<li><code>gENROU.PELEC</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1Pade;
