import { useState } from "react";
import { Search, User } from "lucide-react";
import { AnimatePresence } from "motion/react";
import { ShopCard } from "./components/ShopCard";
import { EmptyLot } from "./components/EmptyLot";
import { ShopDetail } from "./components/ShopDetail";

interface Shop {
  id: string;
  name: string;
  image: string;
  caption?: string;
  visitors: number;
  ecClicks: number;
  description: string;
  products: {
    id: string;
    name: string;
    image: string;
    price?: number;
  }[];
}

const SHOPS: Shop[] = [
  {
    id: "1",
    name: "まどろみ珈琲",
    image: "https://images.unsplash.com/photo-1445116572660-236099ec97a0?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjb3p5JTIwY29mZmVlJTIwc2hvcHxlbnwxfHx8fDE3NjgyMDU1MzV8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
    caption: "朝の光が心地よい小さな焙煎所",
    visitors: 234,
    ecClicks: 47,
    description: "毎週金曜日に焙煎した豆だけをお届けしています。深煎りは苦くなく、浅煎りは酸っぱくない。そんなバランスを大事にしています。",
    products: [
      {
        id: "p1",
        name: "ブレンド豆 200g",
        image: "https://images.unsplash.com/photo-1623658179698-ec7b295754d0?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjb2ZmZWUlMjBiZWFucyUyMGJhZ3xlbnwxfHx8fDE3NjgyMTMyMDN8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
        price: 1400
      },
      {
        id: "p2",
        name: "ドリップセット",
        image: "https://images.unsplash.com/photo-1622868300874-0a1c2a9458fa?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjb2ZmZWUlMjBjdXAlMjBsYXR0ZXxlbnwxfHx8fDE3NjgxODcwNTh8MA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
        price: 2800
      }
    ]
  },
  {
    id: "2",
    name: "ページの隅",
    image: "https://images.unsplash.com/photo-1748465414055-81bbb812c8d7?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxpbmRpZSUyMGJvb2tzdG9yZSUyMHNoZWx2ZXN8ZW58MXx8fHwxNzY4MjA3NDA5fDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
    caption: "詩集と、古い小説と、誰かの日記",
    visitors: 189,
    ecClicks: 31,
    description: "新刊も古本も置いています。店主が気まぐれに選んだ本だけが並ぶ、小さな本屋です。",
    products: [
      {
        id: "p3",
        name: "今月のおすすめ古書",
        image: "https://images.unsplash.com/photo-1633099158362-17b8ba5b27db?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx2aW50YWdlJTIwYm9vayUyMHN0YWNrfGVufDF8fHx8MTc2ODE4NTA1MHww&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
      }
    ]
  },
  {
    id: "3",
    name: "時間の重なり",
    image: "https://images.unsplash.com/photo-1637228393246-c38a4b3d2011?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx2aW50YWdlJTIwY2xvdGhpbmclMjByYWNrfGVufDF8fHx8MTc2ODI1NTUzNnww&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
    caption: "誰かが着ていた服を、また誰かが着る",
    visitors: 312,
    ecClicks: 58,
    description: "ヨーロッパで集めたヴィンテージ服を扱っています。どの服にも物語があります。",
    products: []
  },
  {
    id: "4",
    name: "土の記憶",
    image: "https://images.unsplash.com/photo-1760764541302-e3955fbc6b2b?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjZXJhbWljJTIwcG90dGVyeSUyMGhhbmRtYWRlfGVufDF8fHx8MTc2ODI1ODM2Nnww&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
    caption: "ひとつずつ、手で",
    visitors: 278,
    ecClicks: 52,
    description: "器は使うためのもの。でも、ただそこにあるだけでも良い。そんな器を作っています。",
    products: [
      {
        id: "p4",
        name: "白磁の鉢",
        image: "https://images.unsplash.com/photo-1610701596295-4dc5d6289214?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjZXJhbWljJTIwYm93bCUyMGhhbmRtYWRlfGVufDF8fHx8MTc2ODI1NTE0NHww&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
        price: 3200
      },
      {
        id: "p5",
        name: "花器",
        image: "https://images.unsplash.com/photo-1628799882124-9422c30f3587?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxwb3R0ZXJ5JTIwdmFzZSUyMG1pbmltYWx8ZW58MXx8fHwxNzY4MjU4NDAyfDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
        price: 4500
      }
    ]
  },
  {
    id: "5",
    name: "緑の居場所",
    image: "https://images.unsplash.com/photo-1641816482139-c04a5fe29b90?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxwbGFudCUyMHNob3AlMjBpbmRvb3J8ZW58MXx8fHwxNzY4MjU4MzY3fDA&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
    caption: "部屋に、ひとつ息づく緑を",
    visitors: 421,
    ecClicks: 89,
    description: "観葉植物とドライフラワーのお店。育て方のご相談もどうぞ。",
    products: [
      {
        id: "p6",
        name: "モンステラ 4号鉢",
        image: "https://images.unsplash.com/photo-1562351757-66f3589f30cf?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxob3VzZXBsYW50JTIwcG90dGVkfGVufDF8fHx8MTc2ODI1ODQwMnww&ixlib=rb-4.1.0&q=80&w=1080&utm_source=figma&utm_medium=referral",
        price: 2400
      }
    ]
  }
];

export default function App() {
  const [selectedShop, setSelectedShop] = useState<Shop | null>(null);

  return (
    <div className="min-h-screen bg-white">
      {/* Top Bar - Minimal */}
      <div className="fixed top-0 left-0 right-0 z-40 bg-white/90 backdrop-blur-sm border-b border-gray-100">
        <div className="mx-auto px-4 sm:px-6 py-3 sm:py-4 flex items-center gap-3 sm:gap-4">
          {/* Search */}
          <div className="flex-1 flex items-center gap-2 px-3 sm:px-4 py-2 sm:py-2.5 bg-gray-50 rounded-full">
            <Search className="w-4 h-4 text-gray-400 flex-shrink-0" />
            <input
              type="text"
              placeholder="探す"
              className="flex-1 bg-transparent text-sm outline-none placeholder:text-gray-400"
            />
          </div>
          
          {/* User Icon */}
          <button className="w-9 h-9 flex items-center justify-center rounded-full hover:bg-gray-50 transition-colors flex-shrink-0">
            <User className="w-4 h-4 text-gray-600" />
          </button>
        </div>
      </div>

      {/* Main Content - Vertical Scroll */}
      <div className="pt-20 sm:pt-24 pb-20 sm:pb-32 px-4 sm:px-6">
        <div className="mx-auto">
          {/* Welcome spacing */}
          <div className="h-8 sm:h-12" />

          {/* Shop Cards with Empty Lots - Alternating Left/Right */}
          {SHOPS.map((shop, index) => (
            <div key={shop.id}>
              <ShopCard
                id={shop.id}
                name={shop.name}
                image={shop.image}
                caption={shop.caption}
                visitors={shop.visitors}
                side={index % 2 === 0 ? "left" : "right"}
                products={shop.products}
              />
              
              {/* Insert empty lot after 2nd shop */}
              {index === 1 && <EmptyLot side="left" />}
            </div>
          ))}

          {/* Ending empty lot */}
          <EmptyLot side="right" />
        </div>
      </div>
    </div>
  );
}