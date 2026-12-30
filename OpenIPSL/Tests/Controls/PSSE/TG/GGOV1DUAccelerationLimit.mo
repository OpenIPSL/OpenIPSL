within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1DUAccelerationLimit "SMIB system to test GGOV1DU with its acceleration limiter active and the valve limits reached"
  extends GGOV1DU(gGOV1DU(Rselect=-2, R=0.04, Aset=0.01, Vmin=0.45, Vmax=0.48, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1DU\">GGOV1DU</a> with the acceleration setpoint <code>Aset</code> lowered
from 0.1 to 0.01 pu/s, so that the acceleration of the machine after the fault exceeds it, with a permanent droop <code>R</code> of 4 %
on the governor output (<code>Rselect</code> = -2), and with the valve position limits <code>Vmin</code> and <code>Vmax</code> close to the initial
fuel stroke of 0.467. The transport lag <code>Teng</code> is 0. The acceleration limiter and the droop take the low value select output before the valve
limits, the integrators take it after them.
</p>
<p>Plots to look at:</p>
<ol>
<li><code>gGOV1DU.gGOV1_Accel.FSRA</code> (acceleration limiter) together with <code>gGOV1DU.gGOV1_Power.FSRN</code> (speed governor). The lower of
the two is the low value select output <code>gGOV1DU.min_select.yMin</code>. It is the acceleration limiter from 2.15 s to 2.43 s and from 2.93 s to 3.13 s.</li>
<li><code>gGOV1DU.min_select.yMin</code> together with <code>gGOV1DU.V.y</code>, the same signal after the valve position limits.</li>
<li><code>gGOV1DU.PMECH</code> and <code>gENROU.SPEED</code>, the response of the turbine and the machine. Both are constant before the fault.</li>
</ol>
</html>"));
end GGOV1DUAccelerationLimit;
