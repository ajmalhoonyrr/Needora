import Image from "next/image";

type Props = {
  placeholder: string;
  value?: string;
  onChange?: (value: string) => void;
  name?: string;
  defaultValue?: string;
};

// Controlled when onChange is passed, otherwise a plain input inside a GET form.
export default function SearchBox({ placeholder, value, onChange, name, defaultValue }: Props) {
  return (
    <label className="flex w-full max-w-[720px] items-center gap-3 rounded-2xl border border-[#d5deef] bg-white px-5 py-4 shadow-card">
      <Image src="/icons/search.svg" alt="" width={22} height={22} />
      <input
        type="search"
        name={name}
        value={value}
        defaultValue={defaultValue}
        onChange={onChange ? (e) => onChange(e.target.value) : undefined}
        placeholder={placeholder}
        className="w-full bg-transparent text-[15px] text-ink outline-none placeholder:text-[#8a99b2]"
      />
    </label>
  );
}
