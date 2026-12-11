export const inputClass =
  "w-full rounded-xl border px-4 py-3.5 text-[15px] text-ink outline-none placeholder:text-[#8a99b2] focus:border-brand focus:bg-white";

type BaseProps = {
  label: string;
  name: string;
  error?: string;
};

// red border + links the message to the field so screen readers read it out
function errorProps(name: string, error?: string) {
  return error
    ? { "aria-invalid": true, "aria-describedby": `${name}-error`, className: "border-[#d92d20] bg-white" }
    : { className: "border-line bg-[#f8fafd]" };
}

function Wrapper({ label, name, error, children }: BaseProps & { children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-1.5">
      <label htmlFor={name} className="text-[13px] font-medium text-ink">
        {label}
      </label>
      {children}
      {error && (
        <p id={`${name}-error`} className="text-[13px] text-[#d92d20]">
          {error}
        </p>
      )}
    </div>
  );
}

export function TextField({
  label,
  name,
  error,
  ...rest
}: BaseProps & React.InputHTMLAttributes<HTMLInputElement>) {
  return (
    <Wrapper label={label} name={name} error={error}>
      <input {...rest} {...errorProps(name, error)} id={name} name={name} className={`${inputClass} ${errorProps(name, error).className}`} />
    </Wrapper>
  );
}

export function SelectField({
  label,
  name,
  error,
  placeholder,
  options,
  ...rest
}: BaseProps & { placeholder: string; options: string[] } & React.SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <Wrapper label={label} name={name} error={error}>
      <div className="relative">
        <select
          {...rest}
          {...errorProps(name, error)}
          id={name}
          name={name}
          className={`${inputClass} appearance-none pr-11 ${errorProps(name, error).className}`}
        >
          <option value="">{placeholder}</option>
          {options.map((option) => (
            <option key={option} value={option}>
              {option}
            </option>
          ))}
        </select>
        {/* native arrow is hidden by appearance-none, so draw our own */}
        <svg
          viewBox="0 0 24 24"
          className="pointer-events-none absolute top-1/2 right-4 size-4 -translate-y-1/2 text-muted"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          <path d="m6 9 6 6 6-6" />
        </svg>
      </div>
    </Wrapper>
  );
}

export function TextArea({
  label,
  name,
  error,
  ...rest
}: BaseProps & React.TextareaHTMLAttributes<HTMLTextAreaElement>) {
  return (
    <Wrapper label={label} name={name} error={error}>
      <textarea
        rows={4}
        {...rest}
        {...errorProps(name, error)}
        id={name}
        name={name}
        className={`${inputClass} resize-none ${errorProps(name, error).className}`}
      />
    </Wrapper>
  );
}

export function SubmitButton({
  children,
  loading,
  loadingText = "Sending...",
}: {
  children: React.ReactNode;
  loading?: boolean;
  loadingText?: string;
}) {
  return (
    <button
      type="submit"
      disabled={loading}
      className="mt-1 w-full rounded-xl bg-brand-gradient px-6 py-3.5 text-[15px] font-semibold text-white disabled:opacity-60"
    >
      {loading ? loadingText : children}
    </button>
  );
}
