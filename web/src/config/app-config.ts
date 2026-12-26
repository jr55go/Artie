import { t } from "@/i18n";

import packageJson from "../../package.json";

const currentYear = new Date().getFullYear();

export const APP_CONFIG = {
  name: "Artie",
  version: packageJson.version,
  copyright: `© ${currentYear}, Artie.`,
  meta: {
    title: t("Artie — Autonomous Tech Research Console"),
    description: t("Console for the LLM-driven autonomous tech research system"),
  },
};
