within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestBusFrequencyTwoSteps "Bus frequency when the voltage angle steps twice in one event"
  extends Modelica.Icons.Example;
  inner OpenIPSL.Electrical.SystemBase SysData(fn=60) annotation (Placement(transformation(extent={{-100,80},{-40,100}})));
  OpenIPSL.Electrical.Sources.VoltageSourceReImInput source annotation (Placement(transformation(extent={{-20,-10},{0,10}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses.BusFrequency busFrequency annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  Modelica.Blocks.Sources.RealExpression vRe(y=cos(theta)) annotation (Placement(transformation(extent={{-80,10},{-60,30}})));
  Modelica.Blocks.Sources.RealExpression vIm(y=sin(theta)) annotation (Placement(transformation(extent={{-80,-30},{-60,-10}})));
  OpenIPSL.Types.Angle theta=(if first then 0.3 else 0) + (if second then 0.0056 else 0) "Angle of the source";
  Boolean first(start=false, fixed=true)=time >= 0.5 "First step";
  Boolean second(start=false, fixed=true)=pre(first) "Second step, in response to the first one within the same event";
equation
  connect(vRe.y, source.vRe) annotation (Line(points={{-59,20},{-40,20},{-40,4},{-22,4}}, color={0,0,127}));
  connect(vIm.y, source.vIm) annotation (Line(points={{-59,-20},{-40,-20},{-40,-4},{-22,-4}}, color={0,0,127}));
  connect(source.p, busFrequency.p) annotation (Line(points={{1,0},{40,0}}, color={0,0,255}));
  annotation (experiment(StopTime=1, Tolerance=1e-6), Documentation(info="<html>
<p>
Simulate for 1 second.
</p>
<p>
The angle of the source steps by 0.3 rad at 0.5 s and, in response, by another 0.0056 rad in the same event. The source stays at 60 Hz,
so the bus frequency has to stay at 60 Hz as well.
</p>
<p>Variables of interest:</p>
<ul>
<li><code>busFrequency.f</code></li>
<li><code>busFrequency.dJump</code></li>
</ul>
</html>"));
end TestBusFrequencyTwoSteps;
