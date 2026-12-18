within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1TurbineRating "SMIB system to test GGOV1 with its parameters on the turbine rating"
  extends GGOV1(
    gENROU(M_b=125000000),
    gGOV1(Trate=80000000, M_b=gENROU.M_b, Rselect=1, R=0.04, Dm=0.4, Kimw=0.05, Ldref=0.51, Flag=1, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with a machine base of 125 MVA and a turbine rating
<code>Trate</code> of 80 MW, so that the 40 MW of the machine are 0.32 pu on the machine base and 0.50 pu on the turbine rating. Every parameter
that depends on the base is active: the droop <code>R</code> on the electrical power, the turbine damping <code>Dm</code>, the power
controller <code>Kimw</code>, and the load limit <code>Ldref</code>, 0.51 pu of the turbine rating. The transport lag <code>Teng</code> is 0.
</p>
<p>Plots to look at:</p>
<ol>
<li><code>gGOV1.PMECH</code> and <code>gENROU.PELEC</code>, in per unit on the machine base. Both start at 0.32 and stay there until the fault.</li>
<li><code>gGOV1.gGOV1_Power.s0.y</code>, the measured electrical power on the turbine rating. It starts at 0.50.</li>
<li><code>gGOV1.gGOV1_Temp.FSRT</code> (load limiter) together with <code>gGOV1.gGOV1_Power.FSRN</code> (speed governor). The lower of
the two controls the valve. In this test that is the load limiter from 2.44 s to 2.67 s, as in PSS&reg;E.</li>
</ol>
</html>"));
end GGOV1TurbineRating;
