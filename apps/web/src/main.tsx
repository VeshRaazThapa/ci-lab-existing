import { createRoot } from "react-dom/client";

import { ReportForm } from "./components/ReportForm";

createRoot(document.getElementById("root")!).render(
  <main>
    <h1>Trail reports</h1>
    <ReportForm onSubmit={() => undefined} />
  </main>,
);
