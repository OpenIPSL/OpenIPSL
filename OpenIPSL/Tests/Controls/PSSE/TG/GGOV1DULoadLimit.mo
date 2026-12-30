within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DULoadLimit "SMIB system to test GGOV1DU with its load limiter active"
  extends GGOV1DU(gGOV1DU(Ldref=0.41, Dm=-1, Teng=0.01));
  annotation (
experiment(StopTime=10, Interval=0.002),Documentation(info="<html>
<p>
Simulate for 10 seconds. The output interval is a fifth of the transport lag <code>Teng</code>.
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
<p>Plots to look at:</p>
<ol>
<li><code>gGOV1DU.gGOV1_Temp.FSRT</code> (load limiter) together with <code>gGOV1DU.gGOV1_Power.FSRN</code> (speed governor). The lower of
the two controls the valve. The speed governor does so up to the fault at 2 s; after it the load limiter takes over twice, from about
2.35 s to 2.73 s and from 3.35 s to 3.62 s.</li>
<li>The integrators of the two controllers, <code>gGOV1DU.gGOV1_Temp.s6.y</code> and <code>gGOV1DU.gGOV1_Power.s2.y</code>. They stay close
together, because both follow the low value select output; the integrator of the controller that is not selected does not wind up.</li>
<li><code>gGOV1DU.PMECH</code> and <code>gENROU.SPEED</code>, the response of the turbine and the machine. Both are constant before the fault.</li>
</ol>
</html>"));
end GGOV1DULoadLimit;
