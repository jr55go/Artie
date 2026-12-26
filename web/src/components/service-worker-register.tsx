"use client";

import { useEffect } from "react";

/** Registers the installability worker in secure contexts (HTTPS, localhost). */
export function ServiceWorkerRegister() {
  useEffect(() => {
    if (!("serviceWorker" in navigator) || !window.isSecureContext) {
      return;
    }
    void navigator.serviceWorker.register("/sw.js", { scope: "/" }).catch(() => {
      // Installability is optional; a failed registration must not break the console.
    });
  }, []);
  return null;
}
