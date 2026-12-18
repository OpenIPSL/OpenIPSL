within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DUTurbineRating "SMIB system to test GGOV1DU with its parameters on the turbine rating"
  extends GGOV1DU(
    gENROU(M_b=125000000),
    gGOV1DU(Trate=80000000, M_b=gENROU.M_b, Rselect=-1, R=0.04, Dm=-0.5, Kimw=0.05, Ldref=0.51, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with a machine base of 125 MVA and a turbine rating
<code>Trate</code> of 80 MW, so that the 40 MW of the machine are 0.32 pu on the machine base and 0.50 pu on the turbine rating. The droop
<code>R</code> of 4 % acts on the fuel valve stroke (<code>Rselect</code> = -1), the negative <code>Dm</code> lowers the fuel flow limit with
the speed, the power controller <code>Kimw</code> is active, and the load limit <code>Ldref</code> is 0.51 pu of the turbine rating. The transport
lag <code>Teng</code> is 0.
</p>
<p>Plots to look at:</p>
<ol>
<li><code>gGOV1DU.PMECH</code> and <code>gENROU.PELEC</code>, in per unit on the machine base. Both start at 0.32 and stay there until the fault.</li>
<li><code>gGOV1DU.gGOV1_Turb.VSTROKE</code>, the fuel valve stroke. It starts at 0.533, the stroke for 0.50 pu of the turbine rating.</li>
<li><code>gGOV1DU.gGOV1_Temp.FSRT</code> (load limiter) together with <code>gGOV1DU.gGOV1_Power.FSRN</code> (speed governor). The lower of
the two controls the valve. In this test that is the load limiter from 2.35 s to 2.73 s and from 3.43 s to 3.68 s, as in PSS&reg;E.</li>
</ol>
</html>"));
end GGOV1DUTurbineRating;
