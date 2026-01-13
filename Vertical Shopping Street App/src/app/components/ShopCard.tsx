import { useState } from "react";
import { motion, AnimatePresence } from "motion/react";
import { MapPin, User, Users, UserCircle2, X } from "lucide-react";

interface Product {
  id: string;
  name: string;
  image: string;
  price?: number;
}

interface ShopCardProps {
  id: string;
  name: string;
  image: string;
  caption?: string;
  visitors?: number;
  side: "left" | "right";
  products: Product[];
}

export function ShopCard({ name, image, caption, visitors, side, products }: ShopCardProps) {
  const [isExpanded, setIsExpanded] = useState(false);
  const queueLength = visitors ? Math.min(Math.floor(visitors / 50), 12) : 0;
  
  // Random queue icons for variety
  const queueIcons = [User, Users, UserCircle2];
  const getRandomIcon = (index: number) => {
    const icons = queueIcons;
    return icons[index % icons.length];
  };
  
  return (
    <div className="relative mb-24">
      {/* Collapsed State - Always rendered to maintain layout */}
      <motion.div
        initial={{ opacity: 0, y: 40 }}
        animate={{ opacity: isExpanded ? 0 : 1, y: 0 }}
        transition={{ duration: 0.8, ease: [0.22, 1, 0.36, 1] }}
        className="grid grid-cols-[1fr_60px_1fr] sm:grid-cols-[1fr_80px_1fr] gap-0 items-center"
      >
        {/* Left Side */}
        <div className={`flex ${side === "left" ? "justify-end pr-3 sm:pr-6" : "justify-start pl-3 sm:pl-6"}`}>
          {side === "left" ? (
            // Shop on left
            <div 
              className="max-w-[180px] sm:max-w-[240px] cursor-pointer group"
              onClick={() => setIsExpanded(true)}
            >
              {/* Map Pin */}
              <div className="flex justify-end mb-1.5">
                <MapPin className="w-5 h-5 text-gray-400 group-hover:text-gray-600 transition-colors" fill="currentColor" />
              </div>
              
              {/* Shop Image */}
              <div className="relative aspect-[4/3] overflow-hidden rounded-sm mb-2">
                <img 
                  src={image} 
                  alt={name}
                  className="w-full h-full object-cover"
                />
              </div>
              
              {/* Shop Info */}
              <h3 className="text-sm sm:text-base mb-1 tracking-wide">{name}</h3>
              {caption && (
                <p className="text-xs text-gray-500 leading-relaxed line-clamp-2">
                  {caption}
                </p>
              )}
            </div>
          ) : (
            // Queue on left (when shop is on right)
            <div className="flex items-center gap-1.5 flex-wrap max-w-[120px] sm:max-w-[180px] justify-end">
              {Array.from({ length: queueLength }).map((_, i) => {
                const IconComponent = getRandomIcon(i);
                const randomDelay = Math.random() * 0.3;
                const randomRotate = (Math.random() - 0.5) * 15;
                return (
                  <motion.div
                    key={i}
                    initial={{ opacity: 0, scale: 0, rotate: randomRotate }}
                    animate={{ opacity: 1, scale: 1, rotate: randomRotate }}
                    transition={{ delay: randomDelay, duration: 0.4, ease: "backOut" }}
                  >
                    <IconComponent className="w-3 h-3 sm:w-4 sm:h-4 text-gray-300" />
                  </motion.div>
                );
              })}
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
          {side === "right" ? (
            // Shop on right
            <div 
              className="max-w-[180px] sm:max-w-[240px] cursor-pointer group"
              onClick={() => setIsExpanded(true)}
            >
              {/* Map Pin */}
              <div className="flex justify-start mb-1.5">
                <MapPin className="w-5 h-5 text-gray-400 group-hover:text-gray-600 transition-colors" fill="currentColor" />
              </div>
              
              {/* Shop Image */}
              <div className="relative aspect-[4/3] overflow-hidden rounded-sm mb-2">
                <img 
                  src={image} 
                  alt={name}
                  className="w-full h-full object-cover"
                />
              </div>
              
              {/* Shop Info */}
              <h3 className="text-sm sm:text-base mb-1 tracking-wide">{name}</h3>
              {caption && (
                <p className="text-xs text-gray-500 leading-relaxed line-clamp-2">
                  {caption}
                </p>
              )}
            </div>
          ) : (
            // Queue on right (when shop is on left)
            <div className="flex items-center gap-1.5 flex-wrap max-w-[120px] sm:max-w-[180px]">
              {Array.from({ length: queueLength }).map((_, i) => {
                const IconComponent = getRandomIcon(i);
                const randomDelay = Math.random() * 0.3;
                const randomRotate = (Math.random() - 0.5) * 15;
                return (
                  <motion.div
                    key={i}
                    initial={{ opacity: 0, scale: 0, rotate: randomRotate }}
                    animate={{ opacity: 1, scale: 1, rotate: randomRotate }}
                    transition={{ delay: randomDelay, duration: 0.4, ease: "backOut" }}
                  >
                    <IconComponent className="w-3 h-3 sm:w-4 sm:h-4 text-gray-300" />
                  </motion.div>
                );
              })}
            </div>
          )}
        </div>
      </motion.div>

      {/* Expanded State - Absolute positioned overlay */}
      <AnimatePresence>
        {isExpanded && (
          <>
            {/* Backdrop */}
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              transition={{ duration: 0.2 }}
              className="fixed inset-0 bg-black/20 backdrop-blur-sm z-40"
              onClick={() => setIsExpanded(false)}
            />
            
            {/* Expanded Content */}
            <motion.div
              initial={{ opacity: 0, scale: 0.9, y: 20 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.95, y: 10 }}
              transition={{ 
                duration: 0.35,
                ease: [0.25, 0.46, 0.45, 0.94]
              }}
              className="absolute inset-x-0 top-1/2 -translate-y-1/2 z-50 px-4 sm:px-6"
            >
              <div className="bg-white border border-gray-200 rounded-lg p-4 sm:p-6 shadow-2xl max-w-2xl mx-auto">
                {/* Close Button */}
                <button
                  onClick={() => setIsExpanded(false)}
                  className="absolute top-3 right-3 w-8 h-8 flex items-center justify-center rounded-full bg-gray-100 hover:bg-gray-200 transition-colors z-10"
                >
                  <X className="w-4 h-4" />
                </button>

                {/* Shop Name */}
                <h2 className="text-lg sm:text-xl mb-3 tracking-wide pr-8">
                  {name}
                </h2>
                
                {/* Caption */}
                {caption && (
                  <p className="text-xs sm:text-sm text-gray-600 mb-4 leading-relaxed">
                    {caption}
                  </p>
                )}

                {/* Products Horizontal Scroll */}
                {products.length > 0 ? (
                  <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6 pb-2 scrollbar-hide">
                    <div className="flex gap-3 sm:gap-4 min-w-min">
                      {products.map((product, index) => (
                        <motion.div 
                          key={product.id}
                          initial={{ opacity: 0, y: 20 }}
                          animate={{ opacity: 1, y: 0 }}
                          transition={{ delay: 0.15 + index * 0.05, duration: 0.3 }}
                          className="flex-shrink-0 w-32 sm:w-40"
                        >
                          <div className="aspect-square overflow-hidden rounded-sm mb-2 bg-gray-100">
                            <img 
                              src={product.image} 
                              alt={product.name}
                              className="w-full h-full object-cover"
                            />
                          </div>
                          <p className="text-xs mb-1 line-clamp-2">{product.name}</p>
                          {product.price && (
                            <p className="text-xs text-gray-500">¥{product.price.toLocaleString()}</p>
                          )}
                        </motion.div>
                      ))}
                    </div>
                  </div>
                ) : (
                  <p className="text-xs text-gray-400 text-center py-6">商品準備中</p>
                )}

                {/* Stats */}
                {visitors && (
                  <div className="mt-4 pt-4 border-t border-gray-100 flex items-center gap-4 text-xs text-gray-400">
                    <div className="flex items-center gap-1">
                      <User className="w-3 h-3" />
                      <span>{visitors} 来店</span>
                    </div>
                  </div>
                )}
              </div>
            </motion.div>
          </>
        )}
      </AnimatePresence>
    </div>
  );
}