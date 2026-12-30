within OpenIPSL.NonElectrical.Nonlinear;
block Div0block "Block that implements division by zero protection"
  extends Modelica.Blocks.Interfaces.SI2SO;
  parameter Boolean keepSign=true "= false, if a negative divisor counts as 0, as for an upper limit";
equation
   y =OpenIPSL.NonElectrical.Functions.div0protect(u1, if keepSign then u2 else max(u2, 0));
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
ones included, gives <code>u1/u2</code>, except with <code>keepSign = false</code>.</p>
<p>With <code>keepSign = false</code> a negative divisor counts as 0, so that every <code>u2</code> below
<code>Modelica.Constants.small</code> gives <code>y = u1/Modelica.Constants.small</code>, the rule of this block
before 2026-12-29. For an upper limit this gives a large limit instead of one below the lower limit;
<code>AC8B</code> and <code>ESAC2A</code> divide their upper limit this way.</p>
</html>", revisions="<html>
<ul>
<li>2026-12-29: a negative divisor keeps its sign, as in <code>div0protect</code>; the parameter
<code>keepSign</code>, default <code>true</code>, with <code>false</code> for the rule before this date.</li>
</ul>
</html>"));
end Div0block;
