within OpenIPSL.Examples.LinearizationWithDelays.Data;
record LinearModel "Linear state-space model, der(x) = A*x + B*u, y = C*x + D*u, in deviations from the operating point"
  extends Modelica.Icons.Record;
  parameter Integer nx "Number of states";
  parameter Integer nu "Number of inputs";
  parameter Integer ny "Number of outputs";
  parameter Real A[nx, nx] "State matrix";
  parameter Real B[nx, nu] "Input matrix";
  parameter Real C[ny, nx] "Output matrix";
  parameter Real D[ny, nu] "Feedthrough matrix";
  parameter String xNames[nx] "Names of the states in the linearized model";
  parameter String uNames[nu] "Names of the inputs";
  parameter String yNames[ny] "Names of the outputs";
  annotation (Documentation(info="<html>
<p>
A linear model as a Modelica tool returns it after linearizing a model with top-level inputs <code>u</code> and outputs
<code>y</code> at an operating point (<code>x0</code>, <code>u0</code>, <code>y0</code>):
</p>
<blockquote><pre>
der(dx) = A*dx + B*du
     dy = C*dx + D*du
</pre></blockquote>
<p>
with <code>dx = x - x0</code>, <code>du = u - u0</code> and <code>dy = y - y0</code>.
The names of the states are those of the tool that linearized the model; the order of the states, and so the matrices
<code>A</code>, <code>B</code> and <code>C</code>, may differ from one tool to another, while the eigenvalues of
<code>A</code> and the response from <code>u</code> to <code>y</code> are the same.
</p>
</html>"));
end LinearModel;
