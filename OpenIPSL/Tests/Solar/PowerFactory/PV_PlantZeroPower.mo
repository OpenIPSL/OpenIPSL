within OpenIPSL.Tests.Solar.PowerFactory;
model PV_PlantZeroPower "DIgSILENT PV_Plant that starts without power, as at night"
  extends DIgSILENT_PV(
    voltage(height=0),
    frequency(height=0),
    pv_plant(P_0=0));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The plant starts without power. The DC voltage stays at <code>U_min</code>, 200 V, and the power at 0.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>pv_plant.busbar.Udc</code></li>
<li><code>pv_plant.generator.P</code></li>
</ul>
</html>"));
end PV_PlantZeroPower;
