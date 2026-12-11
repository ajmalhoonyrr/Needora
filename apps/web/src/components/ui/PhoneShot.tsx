import Image from "next/image";

type Props = {
  src: string;
  alt: string;
  className: string;
  priority?: boolean;
};

// App screens rendered from the Needora Figma file at 2x (794x1668), with the
// phone body drawn in. The radius clips the PNG's corners.
export default function PhoneShot({ src, alt, className, priority }: Props) {
  return (
    <div className={`absolute aspect-[794/1668] overflow-hidden rounded-[14.9%/7.1%] ${className}`}>
      <Image src={src} alt={alt} fill priority={priority} sizes="(max-width: 1024px) 60vw, 320px" className="object-cover" />
    </div>
  );
}
