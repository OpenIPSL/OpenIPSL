within OpenIPSL.Examples;
package LinearizationWithDelays "Linearization of models with time delays: GGOV1 with a fixed delay and with its Pade approximation"
  extends Modelica.Icons.ExamplesPackage;

annotation (preferredView="info", Documentation(info="<html>
<p>
This package is an application case on the linearization of power system models that contain a time delay.
It uses the governor/turbine model
<a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.TG.GGOV1\">GGOV1</a>, whose turbine has a transport lag
<code>Teng</code> that can be modelled in two ways (parameter <code>delay</code>):
</p>
<ul>
<li><strong>Fixed Delay</strong> (the default): <code>y = delay(u, Teng)</code>, exact in time simulation, but with no finite-dimensional state-space form for the linearization;</li>
<li><strong>Pade Delay</strong>: a second order Pade approximation of the delay, a linear system with two states that a
Modelica tool can linearize.</li>
</ul>
<p>
The package shows how to compare such model variants in time simulation, how to linearize the differentiable variant in
Dymola, OpenModelica and Wolfram System Modeler, and how to compare the response of the linear model with that of the
nonlinear models. Start with the <a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Readme\">Readme</a>.
</p>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr>
<td><p>Reference</p></td>
<td><p>OpenIPSL issue #292</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-13</p></td>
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
</html>"));
end LinearizationWithDelays;
