within OpenIPSL.NonElectrical.Nonlinear;
model FEX "Rectifier regulation characteristic, FEX=f(IN)"
  Modelica.Blocks.Interfaces.RealInput u "Normalized rectifier load current IN [pu]"
    annotation (Placement(transformation(
          extent={{-70,-10},{-50,10}}), iconTransformation(extent={{-110,-10},{
            -90,10}})));
  Modelica.Blocks.Interfaces.RealOutput y "Rectifier regulation factor FEX [pu]"
    annotation (Placement(transformation(
          extent={{58,-10},{78,10}}), iconTransformation(extent={{100,-10},{120,
            10}})));
equation
  if u <= 0 then
    y = 1;
  elseif u > 0 and u <= 0.433 then
    y = 1 - 0.577*u;
  elseif u > 0.433 and u < 0.75 then
    y = noEvent(if u^2 < 0.75 then sqrt(0.75 - u^2) else 0)
      "Guarded: at an event u can jump beyond sqrt(0.75) while this branch is still the active one";
  elseif u >= 0.75 and u <= 1 then
    y = 1.732*(1 - u);
  else
    y = 0;
  end if;
  annotation (
    Documentation(info="<html>
<p>Rectifier regulation characteristic <code>FEX = f(IN)</code> of IEEE Std. 421.5,
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[IEEE2016]</a>. PSS/E uses the same one in its excitation system
models, <a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-MODELS]</a>.</p>
<p>In many excitation systems a three-phase bridge rectifier turns the AC voltage of an exciter or a transformer into
the field voltage. The reactance through which the current commutates from one phase to the next lowers the rectifier's
output voltage, the more so the larger the field current. The exciter models describe this with</p>
<pre>
IN  = K_C*I_FD/V_E
EFD = V_E*FEX(IN)
</pre>
<p>where <code>V_E</code> is the voltage behind the commutating reactance, <code>I_FD</code> the field current,
<code>K_C</code> the rectifier loading factor, which is proportional to the commutating reactance, and <code>EFD</code>
the field voltage. The input <code>u</code> is <code>IN</code> and the output <code>y</code> is <code>FEX</code>.
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.RectifierCommutationVoltageDrop\">RectifierCommutationVoltageDrop</a>
puts the two equations around this block, and
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.ES.BaseClasses.invFEX\">invFEX</a> goes the other way: it finds
the <code>V_E</code> at which an exciter starts.</p>
<p>The characteristic has one branch for each way the rectifier operates:</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p><code>u</code></p></td>
<td><p><code>y</code></p></td>
<td><p>Rectifier</p></td>
</tr>
<tr>
<td><p><code>u &lt;= 0</code></p></td>
<td><p><code>1</code></p></td>
<td><p>no load, no voltage drop</p></td>
</tr>
<tr>
<td><p><code>0 &lt; u &lt;= 0.433</code></p></td>
<td><p><code>1 - 0.577*u</code></p></td>
<td><p>mode 1</p></td>
</tr>
<tr>
<td><p><code>0.433 &lt; u &lt; 0.75</code></p></td>
<td><p><code>sqrt(0.75 - u^2)</code></p></td>
<td><p>mode 2</p></td>
</tr>
<tr>
<td><p><code>0.75 &lt;= u &lt;= 1</code></p></td>
<td><p><code>1.732*(1 - u)</code></p></td>
<td><p>mode 3</p></td>
</tr>
<tr>
<td><p><code>u &gt; 1</code></p></td>
<td><p><code>0</code></p></td>
<td><p>no output voltage</p></td>
</tr>
</table>
<p>The constants 0.577, 0.433 and 1.732 are <code>1/sqrt(3)</code>, <code>sqrt(3)/4</code> and <code>sqrt(3)</code>,
rounded. The branches therefore do not meet exactly: <code>y</code> steps by 1.5e-4 at
<code>u = 0.433</code> and by 1.3e-5 at <code>u = 0.75</code>.</p>
<p>The square root of mode 2 has a guard, although <code>0.75 - u^2</code> is positive everywhere in that branch. The
relations of the <code>if</code> equation generate events, and a relation keeps its value until the event at which it
changes has been processed. When a fault makes <code>u</code> jump, for example from 0.55 to 1.10, the equations are
first evaluated with the new <code>u</code> and the old branch, which is the square root of a negative number for
every <code>u</code> beyond <code>sqrt(0.75) = 0.866</code>. Wolfram System Modeler 15.0 stopped there in
<a href=\"modelica://OpenIPSL.Examples.Microgrids.UniversityCampus.CampusA.GUnitTest.CTG2\">CTG2</a>, and Dymola 2026x in the
test named below. The Modelica Specification (3.6, &quot;Evaluation Order&quot;) shows <code>noEvent</code> for such a
case, so the branch reads</p>
<pre>
y = noEvent(if u^2 &lt; 0.75 then sqrt(0.75 - u^2) else 0)
</pre>
<ul>
<li>The guard changes neither the characteristic nor its events. In mode 2 its condition is always true, and the 0 is
only used while an event is being processed; the branch that belongs to the new <code>u</code> then replaces it.</li>
<li>Without <code>noEvent</code> the condition <code>u^2 &lt; 0.75</code> would itself keep its old value at the event,
and would protect nothing.</li>
<li><code>sqrt(noEvent(max(0, 0.75 - u^2)))</code> gives the same values, but beyond <code>u = 0.866</code> it is the
square root of exactly 0, whose derivative is not finite. A tool that differentiates the equation for its solver would
divide by zero.</li>
</ul>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.AC7B_FEX\">Tests.Controls.PSSE.ES.AC7B_FEX</a> takes
<code>u</code> from 0.64 to 0.89 in one instant and compares with PSS/E; plot <code>u</code> and <code>y</code> of
<code>aC7B.rectifierCommutationVoltageDrop.fEX</code>.</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>IEEE Std. 421.5-2016; Modelica Language Specification 3.6, &quot;Evaluation Order&quot;</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-24</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/lvanfretti\">@lvanfretti</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),Text(
          extent={{-62,28},{64,-30}},
          textColor={0,0,255},
          textString="FEX=f(IN)")}));
end FEX;
