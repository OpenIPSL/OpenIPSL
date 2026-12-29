within OpenIPSL.NonElectrical.Nonlinear;
block Div0block "Block that implements division by zero protection"
  extends Modelica.Blocks.Interfaces.SI2SO;
equation
   y =OpenIPSL.NonElectrical.Functions.div0protect(u1, u2);
  annotation (Icon(graphics={
        Text(
          extent={{-150,150},{150,110}},
          textString="%name",
          textColor={0,0,255}),
        Line(points={{-100,60},{-60,60},{0,0}}, color={0,0,127}),
        Line(points={{-100,-60},{-60,-60},{0,0}}, color={0,0,127}),
        Ellipse(lineColor={0,0,127}, extent={{-50,-50},{50,50}},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{50,0},{100,0}}, color={0,0,127}),
        Line(points={{-30,0},{30,0}}),
        Ellipse(fillPattern=FillPattern.Solid, extent={{-5,20},{5,30}}),
        Ellipse(fillPattern=FillPattern.Solid, extent={{-5,-30},{5,-20}}),
        Text(
          extent={{-80,90},{82,60}},
          textColor={128,128,128},
          textString="u1 / u2"),
        Text(
          extent={{-100,-60},{100,-100}},
          textColor={238,46,47},
          textString="div0protect")}),
    Documentation(info="<html>
<p>The output is <code>y = u1/u2</code>, computed with
<a href=\"modelica://OpenIPSL.NonElectrical.Functions.div0protect\">div0protect</a>, so that it never divides by
zero: a divisor <code>u2</code> whose magnitude is below <code>Modelica.Constants.small</code> is replaced by that
constant with the sign of <code>u2</code>, and <code>u2 = 0</code> counts as positive. Every other divisor, negative
ones included, gives <code>u1/u2</code>.</p>
</html>"));
end Div0block;
