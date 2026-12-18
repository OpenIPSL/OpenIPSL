within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DroopValveStroke "SMIB system to test GGOV1 with droop on the fuel valve stroke"
  extends GGOV1(gGOV1(Rselect=-1, R=0.04, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with a permanent droop <code>R</code> of 4 %
on the fuel valve stroke, the output of the actuator (<code>Rselect</code> = -1). The load reference starts at <code>R</code> times the initial fuel
stroke, so that nothing moves before the fault.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1.PMECH</code></li>
<li><code>gGOV1.gGOV1_Power.rSELECT.y</code></li>
<li><code>gGOV1.gGOV1_Turb.VSTROKE</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1DroopValveStroke;
