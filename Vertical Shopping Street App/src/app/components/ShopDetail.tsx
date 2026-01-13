import { motion } from "motion/react";
import { X, TrendingUp, ExternalLink } from "lucide-react";

interface Product {
  id: string;
  name: string;
  image: string;
  price?: number;
}

interface ShopDetailProps {
  name: string;
  image: string;
  description: string;
  visitors: number;
  ecClicks: number;
  products: Product[];
  onClose: () => void;
}

export function ShopDetail({ name, image, description, visitors, ecClicks, products, onClose }: ShopDetailProps) {
  return (
    <motion.div
      className="fixed inset-0 bg-white z-50 overflow-y-auto"
      initial={{ y: "100%" }}
      animate={{ y: 0 }}
      exit={{ y: "100%" }}
      transition={{ duration: 0.5, ease: [0.22, 1, 0.36, 1] }}
    >
      {/* Close Button */}
      <button
        onClick={onClose}
        className="fixed top-6 right-6 z-10 w-10 h-10 flex items-center justify-center rounded-full bg-white/80 backdrop-blur-sm hover:bg-white transition-colors"
      >
        <X className="w-5 h-5" />
      </button>

      <div className="min-h-screen px-6 py-12">
        <div className="max-w-3xl mx-auto">
          {/* Hero Image */}
          <motion.div
            className="aspect-[16/9] overflow-hidden rounded-sm mb-12"
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            transition={{ duration: 0.6, delay: 0.2 }}
          >
            <img 
              src={image} 
              alt={name}
              className="w-full h-full object-cover"
            />
          </motion.div>

          {/* Shop Name */}
          <motion.h1
            className="text-3xl mb-6 tracking-wide"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.6, delay: 0.3 }}
          >
            {name}
          </motion.h1>

          {/* Description */}
          <motion.p
            className="text-gray-600 leading-relaxed mb-8"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.6, delay: 0.4 }}
          >
            {description}
          </motion.p>

          {/* Stats */}
          <motion.div
            className="flex items-center gap-6 text-xs text-gray-400 mb-16 pb-16 border-b border-gray-100"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ duration: 0.6, delay: 0.5 }}
          >
            <div className="flex items-center gap-1.5">
              <TrendingUp className="w-3 h-3" />
              <span>{visitors} 来店</span>
            </div>
            <div className="flex items-center gap-1.5">
              <ExternalLink className="w-3 h-3" />
              <span>{ecClicks} 遷移</span>
            </div>
          </motion.div>

          {/* Products Grid */}
          <div className="space-y-20">
            {products.map((product, index) => (
              <motion.div
                key={product.id}
                initial={{ opacity: 0, y: 30 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.6, delay: 0.6 + index * 0.1 }}
              >
                <div className="aspect-square overflow-hidden rounded-sm mb-4">
                  <img 
                    src={product.image} 
                    alt={product.name}
                    className="w-full h-full object-cover"
                  />
                </div>
                <p className="text-sm text-gray-700 mb-1">{product.name}</p>
                {product.price && (
                  <p className="text-xs text-gray-400">¥{product.price.toLocaleString()}</p>
                )}
              </motion.div>
            ))}
          </div>
        </div>
      </div>
    </motion.div>
  );
}
