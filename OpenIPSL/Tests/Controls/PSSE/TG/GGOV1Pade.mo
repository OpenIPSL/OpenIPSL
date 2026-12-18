within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1Pade "SMIB system to test GGOV1 with the Pade approximation of the transport lag Teng"
  extends GGOV1(gGOV1(delay=OpenIPSL.Types.DelayType.PadeDelay));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with the parameter <code>delay</code>
of the governor set to \"Pade Delay\": the transport lag <code>Teng = 0.5</code> s is approximated by a second order
Pade approximation. Unlike the fixed delay, it can be linearised: use this variant for linear analysis, and the comparison below to see
how well it represents the fixed delay.
</p>
<p>
Simulate this test and <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a>, which uses the fixed delay, for 10 seconds each, and plot the same variable of
both in one diagram. The fault is from 2 s to 2.15 s. What to expect:
</p>
<ol>
<li><code>gENROU.SPEED</code> and <code>gENROU.delta</code>: the curves nearly coincide. The largest difference is about 2 % of the
range of each curve. The frequency of the oscillation is the same, about 1 Hz; it decays slightly more slowly with the Pade approximation,
which is easiest to see in the later peaks of the speed.</li>
<li><code>gGOV1.PMECH</code>: here the approximation shows. With the fixed delay the power stays constant until 0.5 s after the fault
begins. With the Pade approximation it moves at once, first down and then up, by up to 0.005 pu. The largest
difference, 0.007 pu, comes at about 2.7 s; from the next peak, at about 3.3 s, the two curves have nearly the same shape, and the
difference fades with the oscillation.</li>
<li><code>gGOV1.gGOV1_Turb.VSTROKE</code>, the valve stroke before the lag: the curves nearly coincide, so the difference in
<code>gGOV1.PMECH</code> comes from the lag and not from the controllers.</li>
</ol>
</html>"));
end GGOV1Pade;
