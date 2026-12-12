within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DULoadLimit "SMIB system to test GGOV1DU with its load limiter active"
  extends GGOV1DU(gGOV1DU(Ldref=0.41, Dm=-1, Teng=0.01));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with the load limiter reference <code>Ldref</code>
just above the initial power, so that the load limiter and the speed governor take over from each other after the fault,
and with a negative <code>Dm</code>, the fuel flow limit of a single shaft gas turbine, which falls with speed. The integrators of both
controllers follow the low value select output.
</p>
<p>
The transport lag <code>Teng</code> is 10 ms: PSS&reg;E limits it to 12 integration steps.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1DU.PMECH</code></li>
<li><code>gGOV1DU.gGOV1_Power.s2.y</code></li>
<li><code>gGOV1DU.gGOV1_Temp.s6.y</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1DULoadLimit;
