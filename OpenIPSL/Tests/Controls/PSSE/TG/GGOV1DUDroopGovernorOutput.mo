within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DUDroopGovernorOutput "SMIB system to test GGOV1DU with droop on the governor output"
  extends GGOV1DU(gGOV1DU(Rselect=-2, R=0.04, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with a permanent droop <code>R</code> of 4 %
on the governor output, the requested fuel stroke before the actuator (<code>Rselect</code> = -2). The load reference starts at <code>R</code> times the initial fuel
stroke, so that nothing moves before the fault.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1DU.PMECH</code></li>
<li><code>gGOV1DU.gGOV1_Power.rSELECT.y</code></li>
<li><code>gGOV1DU.gGOV1_Turb.VSTROKE</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1DUDroopGovernorOutput;
