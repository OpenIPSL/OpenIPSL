within OpenIPSL.Tests.Solar.PowerFactory;
model PVD1PartialTrip "PVD1 at a low frequency at which half of the generation trips"
  extends PVD1(frequency(height=-0.0075));
  annotation (experiment(
      StartTime=0,
      StopTime=2,
      Tolerance=1e-6,
      Interval=0.001), Documentation(info="<html>
<p>
Simulate for 2 seconds.
</p>
<p>
At 1 s the frequency falls to 0.9925 pu and stays there, halfway between <code>Ft0 = 0.99</code>, where all generation is off, and
<code>Ft1 = 0.995</code>, where it starts to trip. Half of the generation trips: the active current falls from 0.6316 to 0.3158 pu, and the
reactive current halves too.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>plantPVD1.pvd1.frequency_tripping.TrpLow</code></li>
<li><code>plantPVD1.pvd1.Ip</code></li>
<li><code>plantPVD1.pvd1.Iq</code></li>
</ul>
</html>"));
end PVD1PartialTrip;
