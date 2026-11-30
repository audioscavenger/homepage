"use client";
import { useEffect, useState } from "react";

export default function UpdateBanner() {
  const [status, setStatus] = useState(null);

  useEffect(() => {
    let cancelled = false;
    fetch("/api/update-status")
      .then((r) => r.json())
      .then((data) => {
        if (!cancelled) {
          setStatus(data);
        }
      })
      .catch(() => {
        if (!cancelled) {
          setStatus({ failed: false });
        }
      });
    return () => {
      cancelled = true;
    };
  }, []);

  // No status file, or success path: no banner.
  if (!status || !status.failed) {
    return null;
  }

  return (
    <div className="w-full p-3 mb-2 bg-red-900 text-white text-sm border border-red-700 rounded" role="alert">
      <strong>Update failed:</strong> {status.tag} ({status.timestamp}) — {status.error || "see server logs"}. Previous
      bundle kept for rollback.
    </div>
  );
}
