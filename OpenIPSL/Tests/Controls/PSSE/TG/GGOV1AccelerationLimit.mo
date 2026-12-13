within OpenIPSL.Tests.Controls.PSSE.TG;
model GGOV1AccelerationLimit "SMIB system to test GGOV1 with its acceleration limiter active"
  extends GGOV1(gGOV1(Aset=0.01, Teng=0));
  annotation (
experiment(StopTime=10),Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The test <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.TG.GGOV1\">GGOV1</a> with the acceleration setpoint <code>Aset</code> lowered
from 0.1 to 0.01 pu/s, so that the acceleration of the machine after the fault exceeds it, and without the transport lag <code>Teng</code>.
</p>
<p>Plots to look at:</p>
<ol>
<li><code>gGOV1.gGOV1_Accel.FSRA</code> (acceleration limiter) together with <code>gGOV1.gGOV1_Power.FSRN</code> (speed governor). The lower of
the two controls the valve. It is the acceleration limiter from 2.15 s to 2.54 s and from 2.97 s to 3.29 s.</li>
<li><code>gGOV1.PMECH</code> and <code>gENROU.SPEED</code>, the response of the turbine and the machine. Both are constant before the fault.</li>
</ol>
</html>"));
end GGOV1AccelerationLimit;
