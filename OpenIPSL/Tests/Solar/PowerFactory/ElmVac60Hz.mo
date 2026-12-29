within OpenIPSL.Tests.Solar.PowerFactory;
model ElmVac60Hz "Voltage source ElmVac at its nominal frequency in a system with 60 Hz"
  extends DIgSILENT_PV(
    SysData(fn=60),
    voltage(height=0),
    frequency(height=0));
  annotation (experiment(StopTime=10), Documentation(info="<html>
<p>
Simulate for 10 seconds.
</p>
<p>
The source runs at its nominal frequency, so its angle stands still at 0, and the plant keeps its power of 300 kW.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>voltage_source.phiu</code></li>
<li><code>pv_plant.generator.P</code></li>
</ul>
</html>"));
end ElmVac60Hz;
