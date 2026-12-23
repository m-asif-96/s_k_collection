type P = React.SVGProps<SVGSVGElement>;
const base = { width: 20, height: 20, fill: "none", stroke: "currentColor", strokeWidth: 1.4, viewBox: "0 0 24 24", "aria-hidden": true } as const;

export const SearchIcon = (p: P) => (<svg {...base} {...p}><circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" /></svg>);
export const BagIcon = (p: P) => (<svg {...base} {...p}><path d="M5 8h14l-1 12H6L5 8Z" /><path d="M9 8V6a3 3 0 0 1 6 0v2" /></svg>);
export const HeartIcon = (p: P) => (<svg {...base} {...p}><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z" /></svg>);
export const UserIcon = (p: P) => (<svg {...base} {...p}><circle cx="12" cy="8" r="4" /><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6" /></svg>);
export const MenuIcon = (p: P) => (<svg {...base} {...p}><path d="M3 7h18M3 12h18M3 17h18" /></svg>);
export const CloseIcon = (p: P) => (<svg {...base} {...p}><path d="M6 6l12 12M18 6 6 18" /></svg>);
export const ArrowIcon = (p: P) => (<svg {...base} {...p}><path d="M4 12h16m-6-6 6 6-6 6" /></svg>);
export const ChevronIcon = (p: P) => (<svg {...base} {...p}><path d="m9 6 6 6-6 6" /></svg>);
export const TruckIcon = (p: P) => (<svg {...base} {...p}><path d="M2 6h11v10H2zM13 10h5l3 3v3h-8" /><circle cx="6" cy="18" r="1.6" /><circle cx="17" cy="18" r="1.6" /></svg>);
export const CashIcon = (p: P) => (<svg {...base} {...p}><rect x="2" y="6" width="20" height="12" rx="1" /><circle cx="12" cy="12" r="2.5" /></svg>);
export const ReturnIcon = (p: P) => (<svg {...base} {...p}><path d="M4 9h11a5 5 0 0 1 0 10H8" /><path d="m8 5-4 4 4 4" /></svg>);
export const ChatIcon = (p: P) => (<svg {...base} {...p}><path d="M4 19.5 5.3 16A8 8 0 1 1 8 18.7L4 19.5Z" /></svg>);
