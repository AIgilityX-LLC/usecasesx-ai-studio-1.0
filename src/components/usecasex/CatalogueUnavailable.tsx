import { Link, useRouter } from "@tanstack/react-router";
import { ErrorState } from "@/components/ui-kit/ErrorState";

/**
 * Shown wherever catalogue use cases fail to load. Never pass provider error
 * text here: visitors get one safe, retryable message on every catalogue view.
 */
export function CatalogueUnavailable({
  onRetry,
  className,
}: {
  onRetry?: () => void;
  className?: string;
}) {
  return (
    <ErrorState
      className={className}
      title="Use cases temporarily unavailable"
      description="We cannot reach the use case repository right now. Please try again. If this continues, the repository connection needs to be restored by an administrator."
      onRetry={onRetry}
      action={
        <Link to="/" className="text-sm underline">
          Back to home
        </Link>
      }
    />
  );
}

/** Route-level version: re-runs the loader before clearing the error. */
export function CatalogueRouteError({ reset }: { reset: () => void }) {
  const router = useRouter();
  return (
    <div className="mx-auto max-w-2xl px-4 py-12">
      <CatalogueUnavailable
        onRetry={() => {
          void router.invalidate().then(reset);
        }}
      />
    </div>
  );
}
