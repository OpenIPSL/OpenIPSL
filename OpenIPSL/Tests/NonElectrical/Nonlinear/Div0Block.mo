within OpenIPSL.Tests.NonElectrical.Nonlinear;
model Div0Block "Test the block Div0Block"
  extends Modelica.Icons.Example;
  OpenIPSL.NonElectrical.Nonlinear.Div0block div0block1
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  Modelica.Blocks.Sources.RealExpression num(y=1.0)
    annotation (Placement(transformation(extent={{-60,2},{-40,22}})));
  Modelica.Blocks.Sources.RealExpression den(y=0.0)
    annotation (Placement(transformation(extent={{-60,-22},{-40,-2}})));
  OpenIPSL.NonElectrical.Nonlinear.Div0block div0block2
    annotation (Placement(transformation(extent={{-20,-80},{20,-40}})));
  Modelica.Blocks.Sources.RealExpression num2(y=1.0)
    annotation (Placement(transformation(extent={{-60,-58},{-40,-38}})));
  Modelica.Blocks.Sources.RealExpression den2(y=-2.0)
    annotation (Placement(transformation(extent={{-60,-82},{-40,-62}})));
equation
  assert(abs(div0block1.y*Modelica.Constants.small - 1) < 1e-9, "1/0 must give 1/Modelica.Constants.small");
  assert(abs(div0block2.y + 0.5) < 1e-9, "1/(-2) must give -0.5");
  connect(num.y, div0block1.u1)
    annotation (Line(points={{-39,12},{-24,12}}, color={0,0,127}));
  connect(den.y, div0block1.u2)
    annotation (Line(points={{-39,-12},{-24,-12}}, color={0,0,127}));
  connect(num2.y, div0block2.u1)
    annotation (Line(points={{-39,-48},{-24,-48}}, color={0,0,127}));
  connect(den2.y, div0block2.u2)
    annotation (Line(points={{-39,-72},{-24,-72}}, color={0,0,127}));
  annotation (Documentation(info="<html>
<p>Two cases of <a href=\"modelica://OpenIPSL.NonElectrical.Nonlinear.Div0block\">Div0block</a>, each checked by an
<code>assert</code>:</p>
<ul>
<li><code>div0block1</code> divides 1 by 0 and gives <code>1/Modelica.Constants.small</code> (4.5e307 with the Modelica
Standard Library 4.0.0);</li>
<li><code>div0block2</code> divides 1 by -2 and gives -0.5: a negative divisor keeps its sign.</li>
</ul>
</html>"));
end Div0Block;
