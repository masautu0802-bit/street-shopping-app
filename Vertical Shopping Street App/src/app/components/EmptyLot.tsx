import { motion } from "motion/react";

interface EmptyLotProps {
  side: "left" | "right";
}

export function EmptyLot({ side }: EmptyLotProps) {
  return (
    <motion.div
      className="mb-24 cursor-pointer"
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      transition={{ duration: 1.2, delay: 0.3 }}
      whileHover={{ opacity: 0.8 }}
    >
      <div className="grid grid-cols-[1fr_60px_1fr] sm:grid-cols-[1fr_80px_1fr] gap-0 items-center">
        {/* Left Side */}
        <div className={`flex ${side === "left" ? "justify-end pr-3 sm:pr-6" : "justify-start pl-3 sm:pl-6"}`}>
          {side === "left" && (
            <div className="max-w-[180px] sm:max-w-[240px] w-full">
              <div className="aspect-[4/3] border border-dashed border-gray-200 rounded-sm flex items-center justify-center">
                <div className="text-center px-4">
                  <p className="text-xs sm:text-sm text-gray-400 mb-0.5">空き地</p>
                  <p className="text-[10px] sm:text-xs text-gray-300">ここにあなたの店を</p>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* Center Road - Simple and Elegant */}
        <div className="h-full flex items-center justify-center relative py-6">
          <div className="absolute inset-0 bg-stone-100">
            {/* Simple center dotted line */}
            <div className="absolute left-1/2 top-0 bottom-0 w-px -translate-x-1/2 border-l border-dashed border-stone-300/60" />
          </div>
        </div>

        {/* Right Side */}
        <div className={`flex ${side === "right" ? "justify-start pl-3 sm:pl-6" : "justify-end pr-3 sm:pr-6"}`}>
          {side === "right" && (
            <div className="max-w-[180px] sm:max-w-[240px] w-full">
              <div className="aspect-[4/3] border border-dashed border-gray-200 rounded-sm flex items-center justify-center">
                <div className="text-center px-4">
                  <p className="text-xs sm:text-sm text-gray-400 mb-0.5">空き地</p>
                  <p className="text-[10px] sm:text-xs text-gray-300">ここにあなたの店を</p>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </motion.div>
  );
}