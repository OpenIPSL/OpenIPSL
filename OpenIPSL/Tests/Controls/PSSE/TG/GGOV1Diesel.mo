within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1Diesel "SMIB system to test GGOV1 with speed dependent fuel flow and damping"
  extends GGOV1(gGOV1(Flag=1, Dm=1, Teng=0.01));
  annotation (
experiment(StopTime=10, Interval=0.002),Documentation(info="<html>
<p>
Simulate for 10 seconds. The output interval is a fifth of the transport lag <code>Teng</code>.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with the settings of a diesel engine: fuel flow
proportional to speed, <code>Flag = 1</code>, and a positive damping coefficient <code>Dm</code>. Before the fault every signal of the model is constant.
</p>
<p>
The transport lag <code>Teng</code> is 10 ms: PSS&reg;E limits it to 12 integration steps.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>gGOV1.PMECH</code></li>
<li><code>gGOV1.gGOV1_Power.s2.y</code></li>
<li><code>gGOV1.gGOV1_Temp.s6.y</code></li>
<li><code>gENROU.SPEED</code></li>
</ul>
</html>"));
end GGOV1Diesel;
