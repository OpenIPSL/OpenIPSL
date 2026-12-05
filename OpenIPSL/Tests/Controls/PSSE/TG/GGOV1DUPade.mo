within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DUPade "SMIB system to test GGOV1DU with the Pade delay option and no transport lag (Teng = 0)"
  extends GGOV1DU(gGOV1DU(delay=OpenIPSL.Types.DelayType.PadeDelay));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with the parameter <code>delay</code>
of the governor set to \"Pade Delay\".
Its transport lag is <code>Teng = 0</code>, so no Pade approximation is used and the signal passes through without delay:
the results are the same as those of the test GGOV1DU.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1DU.PMECH</code></li>
<li><code>gENROU.PELEC</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1DUPade;
