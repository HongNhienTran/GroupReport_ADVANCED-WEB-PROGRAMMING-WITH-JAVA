export function findVariantOffer(sales, productId, variantId) {
  for (const sale of sales) {
    const item = sale.items.find((item) =>
      item.productId === productId && item.variantId === variantId && item.remaining > 0);
    if (item) return { saleId: sale.id, ...item };
  }
  return null;
}

export function flashDiscountPercent(offer) {
  return (100 * (1 - offer.flashSalePrice / offer.regularPrice))
    .toLocaleString('vi-VN', { maximumFractionDigits: 2 });
}
